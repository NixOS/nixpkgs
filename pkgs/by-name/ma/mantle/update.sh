#!/usr/bin/env nix-shell
#! nix-shell -i bash -p curl jq nix-update

set -euo pipefail

owner="samclane"
repo="mantle"
attr="${UPDATE_NIX_ATTR_PATH:-mantle}"

version="$(
  curl -fsSL "https://api.github.com/repos/${owner}/${repo}/releases/latest" |
    jq -r '.tag_name' |
    sed 's/^v//'
)"

nix-update "$attr" --version "$version"
