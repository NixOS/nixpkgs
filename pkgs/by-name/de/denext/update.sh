#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl
# denext's release writes sources.json for each stable version to its own flake repository;
# this copies the newest one here.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
curl -fsSL https://raw.githubusercontent.com/Brainwires/nix-denext/main/sources.json -o sources.json
