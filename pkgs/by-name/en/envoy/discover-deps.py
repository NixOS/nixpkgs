#!/usr/bin/env python3
"""Discover Bazel repository_cache dependencies for an Envoy derivation.

Materializes the derivation's own unpackPhase + patchPhase, runs `bazel build
--nobuild` through a local HTTP proxy configured via
`--experimental_downloader_config`, and writes the exact sha256 -> URL (+
optional canonical ID markers) mapping to deps.json.
"""

import argparse
import hashlib
import http.server
import json
import os
import re
import shlex
import shutil
import socketserver
import subprocess
import sys
import tempfile
import threading
import urllib.error
import urllib.request
from pathlib import Path

BCR_MUTABLE_RE = re.compile(
    r"^https://bcr\.bazel\.build/(bazel_registry\.json|modules/[^/]+/metadata\.json)$"
)


class _ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True


def start_recording_proxy() -> tuple[_ThreadedHTTPServer, int, dict[str, list[str]]]:
    records: dict[str, list[str]] = {}
    lock = threading.Lock()

    class ProxyHandler(http.server.BaseHTTPRequestHandler):
        def _handle(self, method: str) -> None:
            raw = self.path.lstrip("/")
            if raw.startswith("http://") or raw.startswith("https://"):
                candidates = [raw]
            else:
                candidates = ["https://" + raw, "http://" + raw]

            for url in candidates:
                req = urllib.request.Request(
                    url,
                    method=method,
                    headers={"User-Agent": "nixpkgs-bazel-discover-deps"},
                )
                try:
                    with urllib.request.urlopen(req, timeout=120) as resp:
                        data = resp.read() if method == "GET" else b""
                        if method == "GET":
                            sha = hashlib.sha256(data).hexdigest()
                            with lock:
                                urls = records.setdefault(sha, [])
                                if url not in urls:
                                    urls.append(url)
                        self.send_response(resp.status)
                        self.send_header("Content-Length", str(len(data)))
                        self.end_headers()
                        if data:
                            self.wfile.write(data)
                        return
                except urllib.error.HTTPError as exc:
                    self.send_response(exc.code)
                    self.send_header("Content-Length", "0")
                    self.end_headers()
                    return
                except Exception as exc:
                    if url == candidates[-1]:
                        print(
                            f"Proxy error for {url}: {exc}",
                            file=sys.stderr,
                            flush=True,
                        )

            self.send_response(502)
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self) -> None:
            self._handle("GET")

        def do_HEAD(self) -> None:
            self._handle("HEAD")

        def log_message(self, fmt: str, *args: object) -> None:
            pass

    srv = _ThreadedHTTPServer(("127.0.0.1", 0), ProxyHandler)
    port = srv.server_address[1]
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, port, records


def materialize_patched_source(attr: str) -> Path:
    expr = f"""
      let pkgs = import ./. {{}}; in
      (pkgs.{attr}.overrideAttrs (old: {{
        bazelRepoCache = null;
        preBuildPhase = "true";
        buildPhase = "true";
        phases = [ "unpackPhase" "patchPhase" "installPhase" ];
        installPhase = ''
          mkdir -p $out
          cp -a . $out/
        '';
        dontFixup = true;
      }}))
    """
    out = subprocess.check_output(
        ["nix-build", "--no-out-link", "-E", expr], text=True
    ).strip()
    return Path(out)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Discover Bazel repository_cache dependencies and write deps.json."
    )
    parser.add_argument("--attr", required=True, help="Nixpkgs attribute path")
    parser.add_argument(
        "--pkg-dir", help="Package directory containing deps.json"
    )
    parser.add_argument(
        "--deps-file",
        help="Output JSON path (defaults to <pkg-dir>/deps.json)",
    )
    parser.add_argument(
        "--bazel-target",
        action="append",
        dest="bazel_targets",
        required=True,
        help="Bazel target to analyze (repeatable)",
    )
    parser.add_argument(
        "--bazel-flag",
        action="append",
        dest="bazel_flags",
        default=[],
        help="Extra Bazel build flag (repeatable)",
    )
    parser.add_argument(
        "--variant-flag",
        action="append",
        dest="variant_flags",
        default=[],
        help="Per-variant Bazel flag to run discovery across (repeatable)",
    )
    args = parser.parse_args()

    patched_store = materialize_patched_source(args.attr)
    srv, port, records = start_recording_proxy()

    try:
        with tempfile.TemporaryDirectory(prefix="bazel-discover-deps-") as tmp:
            tmp_path = Path(tmp)
            src_dir = tmp_path / "src"
            repo_cache = tmp_path / "repo_cache"
            user_root = tmp_path / "user_root"
            home_dir = tmp_path / "home"
            dl_cfg = tmp_path / "downloader.cfg"

            shutil.copytree(patched_store, src_dir, symlinks=True)
            for root, dirs, files in os.walk(src_dir):
                os.chmod(root, 0o755)
                for name in files:
                    p = os.path.join(root, name)
                    if not os.path.islink(p):
                        os.chmod(p, os.stat(p).st_mode | 0o200)

            repo_cache.mkdir()
            home_dir.mkdir()
            dl_cfg.write_text(f"rewrite (.*) http://127.0.0.1:{port}/$1\n")

            env = os.environ.copy()
            env["HOME"] = str(home_dir)

            variant_runs = [shlex.split(f) for f in args.variant_flags] if args.variant_flags else [[]]
            for extra in variant_runs:
                cmd = [
                    "bazel",
                    "--batch",
                    f"--output_user_root={user_root}",
                    "build",
                    "--nobuild",
                    f"--repository_cache={repo_cache}",
                    f"--experimental_downloader_config={dl_cfg}",
                    *args.bazel_flags,
                    *extra,
                    *args.bazel_targets,
                ]
                print("Running Bazel discovery:", " ".join(cmd), file=sys.stderr, flush=True)
                subprocess.run(cmd, cwd=src_dir, env=env, check=True)

            cas_dir = repo_cache / "content_addressable" / "sha256"
            if not cas_dir.is_dir():
                sys.exit(f"ERROR: expected repo_cache directory at {cas_dir}")

            entries: list[dict[str, object]] = []
            missing: list[str] = []

            for hash_dir in sorted(cas_dir.iterdir()):
                if not hash_dir.is_dir():
                    continue
                sha256 = hash_dir.name
                urls = records.get(sha256, [])
                if not urls:
                    missing.append(sha256)
                    continue

                # Skip mutable BCR files (metadata.json is only fetched online for
                # yanked-version checks; bazel_registry.json is synthesized locally).
                if all(BCR_MUTABLE_RE.match(u) for u in urls):
                    continue

                entry: dict[str, object] = {
                    "sha256": sha256,
                    "urls": sorted(urls),
                }
                canonical_ids = sorted(
                    p.name for p in hash_dir.iterdir() if p.name.startswith("id-")
                )
                if canonical_ids:
                    entry["canonicalIds"] = canonical_ids

                entries.append(entry)

            if missing:
                sys.exit(
                    f"ERROR: {len(missing)} repo_cache hashes had no recorded URL: "
                    + ", ".join(missing[:10])
                )

            if args.deps_file:
                deps_path = Path(args.deps_file)
            elif args.pkg_dir:
                deps_path = Path(args.pkg_dir) / "deps.json"
            else:
                sys.exit("ERROR: either --deps-file or --pkg-dir must be provided")
            # Build the exact filtered repo_cache layout and compute its NAR hash.
            out_dir = tmp_path / "fod_out"
            out_cas = out_dir / "repo_cache" / "content_addressable" / "sha256"
            for entry in entries:
                sha256 = str(entry["sha256"])
                dst_dir = out_cas / sha256
                dst_dir.mkdir(parents=True, exist_ok=True)
                src_file = cas_dir / sha256 / "file"
                dst_file = dst_dir / "file"
                shutil.copyfile(src_file, dst_file)
                os.chmod(dst_file, 0o644)
                for cid in entry.get("canonicalIds", []):
                    cid_path = dst_dir / str(cid)
                    cid_path.write_bytes(b"")
                    os.chmod(cid_path, 0o644)

            nar_hash = subprocess.check_output(
                ["nix-hash", "--type", "sha256", "--sri", str(out_dir)],
                text=True,
            ).strip()

            deps_path.write_text(
                json.dumps({"hash": nar_hash, "entries": entries}, indent=2) + "\n"
            )
            print(
                f"Wrote {len(entries)} entries (hash {nar_hash}) to {deps_path}",
                file=sys.stderr,
                flush=True,
            )
    finally:
        srv.shutdown()


if __name__ == "__main__":
    main()
