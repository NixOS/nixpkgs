#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts curl jq nix-update
#shellcheck shell=bash
set -euo pipefail

nix-update throne --subpackage core

url="https://api.github.com/repos/throneproj/routeprofiles/commits/rule-set"
rev="$(curl -fsSL "$url" | jq -r .sha)"
update-source-version throne.srslist "$rev" --source-key=out --version-key=rev

