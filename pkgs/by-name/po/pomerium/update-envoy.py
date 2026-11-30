#!/usr/bin/env python3
"""Update script for pkgs/by-name/po/pomerium-envoy.

Determines the target github.com/pomerium/envoy-custom revision from the
currently packaged `pomerium` derivation's `go.mod`, updates version/rev/hash
in package.nix, and invokes pomerium-envoy.discoverDeps to regenerate deps.json.
"""

import argparse
import json
import os
import re
import subprocess
import urllib.request

PKG_DIR = "pkgs/by-name/po/pomerium"
PKG_NIX = os.path.join(PKG_DIR, "pomerium-envoy.nix")
DEPS_JSON = os.path.join(PKG_DIR, "envoy-deps.json")


def github_get_json(url: str) -> dict:
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "nixpkgs-pomerium-envoy-updater",
    }
    token = os.environ.get("GITHUB_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req) as resp:
        return json.load(resp)


def prefetch_sri(url: str) -> str:
    base32 = subprocess.check_output(
        ["nix-prefetch-url", "--unpack", "--type", "sha256", url], text=True
    ).strip().splitlines()[-1]
    return subprocess.check_output(
        ["nix", "hash", "to-sri", "--type", "sha256", base32], text=True
    ).strip()


def resolve_from_pomerium_gomod() -> tuple[str, str]:
    """Return (version, rev) from pomerium.src/go.mod's envoy-custom requirement."""
    pomerium_src = subprocess.check_output(
        ["nix-build", "--no-out-link", "-A", "pomerium.src"], text=True
    ).strip()
    gomod = open(os.path.join(pomerium_src, "go.mod")).read()
    m = re.search(r"github\.com/pomerium/envoy-custom\s+(v[^\s]+)", gomod)
    if not m:
        raise RuntimeError("Could not find github.com/pomerium/envoy-custom in pomerium go.mod")
    mod_ver = m.group(1)

    # Go pseudo-version: e.g. v1.37.0-rc3.0.20261001211751-8b998d0f6ff3
    # or v0.0.0-20261001211751-8b998d0f6ff3
    pseudo = re.match(
        r"^v([0-9]+\.[0-9]+\.[0-9]+(?:-[^.\s]+)?)\.(?:0\.)?(\d{4})(\d{2})(\d{2})\d{6}-([0-9a-f]{12})$",
        mod_ver,
    ) or re.match(
        r"^v([0-9]+\.[0-9]+\.[0-9]+)-(\d{4})(\d{2})(\d{2})\d{6}-([0-9a-f]{12})$",
        mod_ver,
    )
    if pseudo:
        base, yyyy, mm, dd, short_sha = pseudo.groups()
        commit = github_get_json(
            f"https://api.github.com/repos/pomerium/envoy-custom/commits/{short_sha}"
        )
        return f"{base}-unstable-{yyyy}-{mm}-{dd}", commit["sha"]

    # Regular release tag: e.g. v1.38.9
    ref = github_get_json(
        f"https://api.github.com/repos/pomerium/envoy-custom/git/ref/tags/{mod_ver}"
    )
    obj = ref["object"]
    rev = github_get_json(obj["url"])["object"]["sha"] if obj["type"] == "tag" else obj["sha"]
    return mod_ver.lstrip("v"), rev


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--discover-deps", required=True, help="Path to pomerium-envoy.discoverDeps script"
    )
    parser.add_argument("--skip-version-bump", action="store_true")
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    if not args.skip_version_bump:
        new_version, new_rev = resolve_from_pomerium_gomod()
        txt = open(PKG_NIX).read()
        old_rev_m = re.search(r'rev\s*=\s*"([0-9a-f]{40})";', txt)
        if old_rev_m and old_rev_m.group(1) == new_rev and not args.force:
            print(f"pomerium-envoy is already at {new_version} ({new_rev}).")
            return 0

        print(f"Updating pomerium-envoy to {new_version} ({new_rev})")
        new_hash = prefetch_sri(
            f"https://github.com/pomerium/envoy-custom/archive/{new_rev}.tar.gz"
        )
        txt = re.sub(r'(version\s*=\s*")[^"]+(";)', rf"\g<1>{new_version}\g<2>", txt, count=1)
        txt = re.sub(r'(rev\s*=\s*")[0-9a-f]{40}(";)', rf"\g<1>{new_rev}\g<2>", txt, count=1)
        txt = re.sub(r'(hash\s*=\s*")sha256-[^"]+(";)', rf"\g<1>{new_hash}\g<2>", txt, count=1)
        with open(PKG_NIX, "w") as f:
            f.write(txt)

    subprocess.check_call(
        [args.discover_deps, "--attr", "pomerium.envoy", "--deps-file", DEPS_JSON]
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
