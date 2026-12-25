#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gnused gawk nix

set -euo pipefail

ROOT="$(dirname "$(readlink -f "$0")")"
NIX_DRV="$ROOT/package.nix"
if [ ! -f "$NIX_DRV" ]; then
  echo "ERROR: cannot find nomad-bin in $ROOT"
  exit 1
fi

calc_hash() {
  local version=$1
  local arch=$2
  local url="https://releases.hashicorp.com/nomad/${version}/nomad_${version}_${arch}.zip"
  local zip_hash
  zip_hash=$(nix-prefetch-url --unpack "$url")
  nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$zip_hash"
}

replace_hash() {
  sed -i "s#$1 = \"sha256-.\{44\}\"#$1 = \"$2\"#" "$NIX_DRV"
}

NOMAD_VER=$(curl -Ls -w "%{url_effective}" -o /dev/null https://github.com/hashicorp/nomad/releases/latest | awk -F'/' '{print $NF}' | sed 's/^v//')

sed -i "s/version = \".*\"/version = \"$NOMAD_VER\"/" "$NIX_DRV"

replace_hash "x86_64-linux" "$(calc_hash "$NOMAD_VER" linux_amd64)"
replace_hash "aarch64-linux" "$(calc_hash "$NOMAD_VER" linux_arm64)"
replace_hash "aarch64-darwin" "$(calc_hash "$NOMAD_VER" darwin_arm64)"
