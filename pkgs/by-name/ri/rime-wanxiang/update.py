#! /usr/bin/env nix-shell
#! nix-shell -i python3 -p 'python3.withPackages (ps: with ps; [ requests tomli-w ])'
# ruff: noqa: EXE005

import json
import os
import re
import sys
import tomllib
from pathlib import Path

import requests  # ty: ignore[import-not-found]
import tomli_w  # ty: ignore[import-not-found]

UPSTREAM_URL = "https://api.github.com/repos/amzxyz/rime-wanxiang/releases/latest"
MANIFEST_FILE = Path("manifest.toml")

os.chdir(Path(__file__).resolve().parent)
with MANIFEST_FILE.open("rb") as f:
    old_version = tomllib.load(f)["version"]
expected_old_version = os.environ.get("UPDATE_NIX_OLD_VERSION")
if expected_old_version and expected_old_version != old_version:
    raise ValueError(
        f"Expected old version {expected_old_version}, found {old_version}"
    )

with requests.get(
    UPSTREAM_URL,
    headers={
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2026-03-10",
    },
) as r:
    r.raise_for_status()
    upstream_manifest = r.json()

version = upstream_manifest["tag_name"].removeprefix("v")
if not re.match(r"[0-9]", version):
    raise Exception(f"Bad upstream version: {version}")  # noqa: TRY002
if version == old_version:
    print("[]")
    sys.exit(0)

sources = {}
for a in upstream_manifest["assets"]:
    m = re.fullmatch(r"rime-wanxiang-([\w-]+)\.zip", a["name"])
    if not m:
        continue
    sources[m[1]] = {
        "url": a["browser_download_url"],
        "sha256": a["digest"].removeprefix("sha256:"),
    }


with MANIFEST_FILE.open("wb") as f:
    tomli_w.dump({"version": version, "sources": sources}, f)

print(
    json.dumps(
        [
            {
                "attrPath": os.environ.get("UPDATE_NIX_ATTR_PATH", "rime-wanxiang"),
                "oldVersion": old_version,
                "newVersion": version,
                "files": [str(MANIFEST_FILE.resolve())],
            }
        ]
    )
)
