#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts coreutils gnused ripgrep

set -euo pipefail

ROOT="$(dirname "$(readlink -f "$0")")"
NIX_DRV="$ROOT/package.nix"
if [ ! -f "$NIX_DRV" ]; then
  echo "ERROR: cannot find package.nix in $ROOT"
  exit 1
fi

fetch_plat() {
  local VER="$1"
  local PLAT="$2"
  local URL="https://github.com/floci-io/floci-cli/releases/download/${VER}/floci-${PLAT}"
  nix --extra-experimental-features nix-command hash convert --to sri --hash-algo sha256 "$(nix-prefetch-url --type sha256 "$URL")"
}

replace_hash() {
  sed -i "s#$1 = \"sha256-.\{44\}\"#$1 = \"$2\"#" "$NIX_DRV"
}

VER=$(list-git-tags --url=https://github.com/floci-io/floci-cli | rg '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)

sed -i "s/version = \".*\"/version = \"$VER\"/" "$NIX_DRV"

replace_hash "x86_64-linux"   "$(fetch_plat "$VER" "linux-amd64")"
replace_hash "aarch64-linux"  "$(fetch_plat "$VER" "linux-arm64-baseline")"
replace_hash "aarch64-darwin" "$(fetch_plat "$VER" "darwin-arm64")"
