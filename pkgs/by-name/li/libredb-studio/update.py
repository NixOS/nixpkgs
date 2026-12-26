import base64
import hashlib
import json
from pathlib import Path
from urllib.request import urlopen


def sri(digest):
    return "sha256-" + base64.b64encode(digest).decode()


with urlopen("https://api.github.com/repos/libredb/libredb-studio/releases/latest") as response:
    release = json.load(response)

version = release["tag_name"]
with urlopen(f"https://raw.githubusercontent.com/libredb/libredb-studio/{version}/packaging/linux/libredb-studio") as response:
    sources = {"version": version, "launcher": sri(hashlib.file_digest(response, "sha256").digest())}

assets = {asset["name"]: asset for asset in release["assets"]}
for arch in ("x64", "arm64"):
    asset = assets[f"libredb-studio-standalone-{version}-linux-{arch}.tar.gz"]
    algorithm, digest = asset["digest"].split(":")
    if algorithm != "sha256":
        raise ValueError(f"Unexpected release digest: {asset['digest']}")
    sources[arch] = sri(bytes.fromhex(digest))

Path("pkgs/by-name/li/libredb-studio/sources.json").write_text(json.dumps(sources, indent=2) + "\n")
