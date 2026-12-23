#!/usr/bin/env nix-shell
#!nix-shell -i bash -p nix common-updater-scripts coreutils gnugrep

# shellcheck shell=bash

set -euo pipefail

latestVersion=$(
    list-git-tags --url=https://github.com/sabnzbd/sabnzbd |
        grep -E '^[0-9.]+$' |
        sort -V |
        tail -n 1
)
update-source-version sabnzbd "$latestVersion"

# SABnzbd disables downloads if the sabctools major or minor version differs.
src=$(nix-build --no-out-link -A sabnzbd.src)
sabctoolsVersion=$(grep -Po '^sabctools==\K[0-9.]+$' "$src/requirements.txt")
update-source-version python3Packages.sabctools "$sabctoolsVersion"
