#!/usr/bin/env python3
"""Fetch Bazel repository_cache entries from deps.json into a single FOD."""

from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

CHUNK_SIZE = 1024 * 1024
MAX_RETRIES = 4


def fetch_entry(entry: dict[str, object], cas_dir: Path) -> str:
    sha256 = str(entry["sha256"])
    urls = [str(u) for u in entry["urls"]]
    canonical_ids = [str(cid) for cid in entry.get("canonicalIds", [])]

    entry_dir = cas_dir / sha256
    entry_dir.mkdir(parents=True, exist_ok=True)
    dest = entry_dir / "file"

    last_err: Exception | None = None
    for url in urls:
        for attempt in range(1, MAX_RETRIES + 1):
            try:
                req = urllib.request.Request(
                    url, headers={"User-Agent": "nixpkgs-bazel-repo-cache/1.0"}
                )
                h = hashlib.sha256()
                tmp = entry_dir / ".file.tmp"
                with urllib.request.urlopen(req, timeout=60) as resp, open(
                    tmp, "wb"
                ) as out:
                    while True:
                        chunk = resp.read(CHUNK_SIZE)
                        if not chunk:
                            break
                        h.update(chunk)
                        out.write(chunk)
                got = h.hexdigest()
                if got != sha256:
                    tmp.unlink(missing_ok=True)
                    raise ValueError(
                        f"sha256 mismatch for {url}: expected {sha256}, got {got}"
                    )
                os.chmod(tmp, 0o644)
                tmp.replace(dest)
                for cid in canonical_ids:
                    cid_path = entry_dir / cid
                    cid_path.write_bytes(b"")
                    os.chmod(cid_path, 0o644)
                return sha256
            except Exception as err:
                last_err = err
                if attempt < MAX_RETRIES:
                    time.sleep(min(2 ** (attempt - 1), 8))
        print(
            f"WARN: failed all retries for {url}: {last_err}",
            file=sys.stderr,
            flush=True,
        )

    raise RuntimeError(f"Failed to fetch {sha256} from {urls}: {last_err}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--deps-file", required=True, help="Path to deps.json")
    parser.add_argument("--out", required=True, help="Output store directory")
    parser.add_argument(
        "--jobs", type=int, default=8, help="Parallel download workers"
    )
    args = parser.parse_args()

    entries = json.loads(Path(args.deps_file).read_text())["entries"]
    cas_dir = Path(args.out) / "repo_cache" / "content_addressable" / "sha256"
    cas_dir.mkdir(parents=True, exist_ok=True)

    print(
        f"Fetching {len(entries)} Bazel repo_cache entries with {args.jobs} workers...",
        file=sys.stderr,
        flush=True,
    )
    done = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(fetch_entry, e, cas_dir) for e in entries]
        for fut in concurrent.futures.as_completed(futures):
            fut.result()
            done += 1
            if done % 200 == 0 or done == len(entries):
                print(
                    f"Fetched {done}/{len(entries)} entries",
                    file=sys.stderr,
                    flush=True,
                )


if __name__ == "__main__":
    main()
