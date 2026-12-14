#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p python3 nix-update nixfmt git

"""Lock-step updater for the eduMEET core packages pinned to edumeet/edumeet *-stable releases."""

import base64
import configparser
import hashlib
import io
import json
import os
import re
import subprocess
import sys
import tarfile
import urllib.request
from pathlib import Path

PACKAGES = (
    "edumeet-client",
    "edumeet-room-server",
    "edumeet-media-node",
    "edumeet-management-server",
)

UPSTREAM_UMBRELLA_REPO = "https://github.com/edumeet/edumeet.git"
STABLE_TAG_RE = re.compile(r"^refs/tags/((?:\d+\.)+\d+)-(\d{8})-stable$")
SEMVER_RE = re.compile(r'version = "([^"]+)";')
REV_RE = re.compile(r'rev = "([^"]+)";')
HASH_RE = re.compile(r'hash = "([^"]+)";')
HEX40_RE = re.compile(r"^[0-9a-f]{40}$")
SKIP_WRAPS = {"catch2.wrap", "wingetopt.wrap"}


def log(msg: str) -> None:
    print(msg, file=sys.stderr, flush=True)


def http_get(url: str, headers: dict[str, str] | None = None) -> bytes:
    req = urllib.request.Request(url, headers=headers or {})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def http_get_json(url: str, headers: dict[str, str] | None = None) -> dict:
    return json.loads(http_get(url, headers=headers).decode("utf-8"))


def get_latest_stable_tag() -> str:
    out = subprocess.check_output(
        ["git", "ls-remote", "--tags", UPSTREAM_UMBRELLA_REPO, "refs/tags/*-stable"],
        text=True,
    )
    candidates: list[tuple[tuple[tuple[int, ...], str], str]] = []
    for line in out.splitlines():
        parts = line.split("\t", 1)
        if len(parts) != 2:
            continue
        m = STABLE_TAG_RE.match(parts[1])
        if m:
            ver_tuple = tuple(int(x) for x in m.group(1).split("."))
            date_str = m.group(2)
            candidates.append(((ver_tuple, date_str), f"{m.group(1)}-{date_str}-stable"))
    if not candidates:
        raise RuntimeError(f"No *-stable tags found on {UPSTREAM_UMBRELLA_REPO}")
    candidates.sort(key=lambda item: item[0])
    return candidates[-1][1]


def get_docker_revision(repo: str, tag: str) -> str:
    token_data = http_get_json(
        f"https://auth.docker.io/token?service=registry.docker.io&scope=repository:edumeet/{repo}:pull"
    )
    auth_header = {"Authorization": f"Bearer {token_data['token']}"}
    manifest = http_get_json(
        f"https://registry-1.docker.io/v2/edumeet/{repo}/manifests/{tag}",
        headers={
            **auth_header,
            "Accept": ", ".join(
                [
                    "application/vnd.oci.image.index.v1+json",
                    "application/vnd.docker.distribution.manifest.list.v2+json",
                    "application/vnd.oci.image.manifest.v1+json",
                    "application/vnd.docker.distribution.manifest.v2+json",
                ]
            ),
        },
    )
    manifests = manifest.get("manifests")
    if manifests:
        digest = manifests[0]["digest"]
        manifest = http_get_json(
            f"https://registry-1.docker.io/v2/edumeet/{repo}/manifests/{digest}",
            headers={
                **auth_header,
                "Accept": ", ".join(
                    [
                        "application/vnd.oci.image.manifest.v1+json",
                        "application/vnd.docker.distribution.manifest.v2+json",
                    ]
                ),
            },
        )
    config_digest = manifest["config"]["digest"]
    config = http_get_json(
        f"https://registry-1.docker.io/v2/edumeet/{repo}/blobs/{config_digest}",
        headers=auth_header,
    )
    rev = config.get("config", {}).get("Labels", {}).get("org.opencontainers.image.revision", "")
    if not HEX40_RE.match(rev):
        raise RuntimeError(
            f"Invalid or missing org.opencontainers.image.revision for edumeet/{repo}:{tag}: {rev!r}"
        )
    return rev


def extract_attr(text: str, pattern: re.Pattern[str], label: str, path: Path) -> str:
    m = pattern.search(text)
    if not m:
        raise RuntimeError(f"Could not find {label} in {path}")
    return m.group(1)


def replace_first(text: str, pattern: re.Pattern[str], replacement: str, path: Path) -> str:
    new_text, count = pattern.subn(replacement, text, count=1)
    if count != 1:
        raise RuntimeError(f"Expected 1 replacement for {pattern.pattern} in {path}, got {count}")
    return new_text


def update_mediasoup_worker(pkg_dir: Path, media_node_rev: str) -> list[str]:
    yarn_lock = http_get(
        f"https://raw.githubusercontent.com/edumeet/edumeet-media-node/{media_node_rev}/yarn.lock"
    ).decode("utf-8")
    m = re.search(r'^"mediasoup@npm:[^"]+":\r?\n\s+version:\s+(\S+)', yarn_lock, re.MULTILINE)
    if not m:
        raise RuntimeError("Could not find resolved mediasoup version in edumeet-media-node/yarn.lock")
    new_ms_ver = m.group(1)

    worker_nix = pkg_dir / "mediasoup-worker.nix"
    worker_text = worker_nix.read_text(encoding="utf-8")
    old_ms_ver = extract_attr(worker_text, SEMVER_RE, "mediasoup-worker version", worker_nix)
    if old_ms_ver == new_ms_ver:
        return []

    log(f"Updating mediasoup-worker: {old_ms_ver} -> {new_ms_ver}")
    tgz_bytes = http_get(f"https://registry.npmjs.org/mediasoup/-/mediasoup-{new_ms_ver}.tgz")
    sri_hash = "sha256-" + base64.b64encode(hashlib.sha256(tgz_bytes).digest()).decode("ascii")

    entries = []
    with tarfile.open(fileobj=io.BytesIO(tgz_bytes), mode="r:gz") as tf:
        for member in sorted(tf.getmembers(), key=lambda x: x.name):
            if not (member.name.startswith("package/worker/subprojects/") and member.name.endswith(".wrap")):
                continue
            wrap_name = member.name.rsplit("/", 1)[-1]
            if wrap_name in SKIP_WRAPS:
                continue
            cp = configparser.ConfigParser()
            extracted = tf.extractfile(member)
            if extracted is None:
                continue
            cp.read_string(extracted.read().decode("utf-8"))
            sec = cp["wrap-file"]
            entries.append(
                {
                    "url": sec["source_url"],
                    "name": sec["source_filename"],
                    "sha256": sec["source_hash"],
                }
            )
            if "patch_url" in sec:
                entries.append(
                    {
                        "url": sec["patch_url"],
                        "name": sec["patch_filename"],
                        "sha256": sec["patch_hash"],
                    }
                )

    subprojects_json = pkg_dir / "mediasoup-subprojects.json"
    subprojects_json.write_text(json.dumps(entries, indent=2) + "\n", encoding="utf-8")

    worker_text = replace_first(worker_text, SEMVER_RE, f'version = "{new_ms_ver}";', worker_nix)
    worker_text = replace_first(worker_text, HASH_RE, f'hash = "{sri_hash}";', worker_nix)
    worker_nix.write_text(worker_text, encoding="utf-8")
    return [str(worker_nix), str(subprojects_json)]


def main() -> None:
    nixpkgs_root = Path(__file__).resolve().parents[4]
    client_nix = nixpkgs_root / "pkgs/by-name/ed/edumeet-client/package.nix"
    current_version = extract_attr(
        client_nix.read_text(encoding="utf-8"),
        SEMVER_RE,
        "version",
        client_nix,
    )

    latest_tag = get_latest_stable_tag()
    if latest_tag == current_version:
        log(f"edumeet is already at {latest_tag}")
        if os.environ.get("UPDATE_NIX_ATTR_PATH"):
            print("[]")
        return

    log(f"Found new eduMEET rolling release tag: {current_version} -> {latest_tag}")
    revisions = {pkg: get_docker_revision(pkg, latest_tag) for pkg in PACKAGES}

    child_env = {k: v for k, v in os.environ.items() if not k.startswith("UPDATE_NIX_")}
    changes = []
    nix_files_to_format: list[str] = []

    for pkg in PACKAGES:
        pkg_dir = nixpkgs_root / "pkgs/by-name/ed" / pkg
        pkg_nix = pkg_dir / "package.nix"
        text = pkg_nix.read_text(encoding="utf-8")
        old_pkg_version = extract_attr(text, SEMVER_RE, "version", pkg_nix)

        text = replace_first(text, SEMVER_RE, f'version = "{latest_tag}";', pkg_nix)
        text = replace_first(text, REV_RE, f'rev = "{revisions[pkg]}";', pkg_nix)
        pkg_nix.write_text(text, encoding="utf-8")

        extra_files: list[str] = []
        if pkg == "edumeet-media-node":
            extra_files.extend(update_mediasoup_worker(pkg_dir, revisions[pkg]))

        log(f"Running nix-update --version=skip {pkg} (rev {revisions[pkg]})")
        subprocess.run(
            ["nix-update", "--version=skip", pkg],
            cwd=nixpkgs_root,
            env=child_env,
            stdout=sys.stderr,
            check=True,
        )

        pkg_files = [str(pkg_nix)]
        missing_hashes = pkg_dir / "missing-hashes.json"
        if missing_hashes.exists():
            pkg_files.append(str(missing_hashes))
        pkg_files.extend(extra_files)
        nix_files_to_format.extend(f for f in pkg_files if f.endswith(".nix"))

        changes.append(
            {
                "attrPath": pkg,
                "oldVersion": old_pkg_version,
                "newVersion": latest_tag,
                "files": pkg_files,
                "commitBody": f"https://github.com/edumeet/edumeet/releases/tag/{latest_tag}",
            }
        )

    subprocess.run(
        ["nixfmt", *nix_files_to_format],
        cwd=nixpkgs_root,
        stdout=sys.stderr,
        check=True,
    )

    if os.environ.get("UPDATE_NIX_ATTR_PATH"):
        print(json.dumps(changes))


if __name__ == "__main__":
    main()
