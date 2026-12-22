#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. -i bash -p nix-update nix jq

set -euo pipefail

nix-update audiobookshelf "$@"
src=$(nix-build --no-out-link -A audiobookshelf.src)
clientVersion=$(jq -er '.clientReactRelease | capture("^v(?<version>[0-9].*)$").version' "$src/package.json")
nix-update audiobookshelf.client --version="$clientVersion"
