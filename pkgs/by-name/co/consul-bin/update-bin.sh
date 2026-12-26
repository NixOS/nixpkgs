#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq gnused nix

set -euo pipefail

NIX_DRV="$(dirname "$(readlink -f "$0")")/package.nix"

version=$(curl -fsSL https://api.releases.hashicorp.com/v1/releases/consul/latest | jq -r .version)

calc_hash() {
  local url="https://releases.hashicorp.com/consul/${version}/consul_${version}_$1.zip"
  nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri \
    "$(nix-prefetch-url --unpack "$url")"
}

replace_hash() {
  sed -i "s#$1 = \"sha256-.\{44\}\"#$1 = \"$2\"#" "$NIX_DRV"
}

sed -i "s/version = \".*\"/version = \"$version\"/" "$NIX_DRV"
replace_hash x86_64-linux "$(calc_hash linux_amd64)"
replace_hash aarch64-linux "$(calc_hash linux_arm64)"
replace_hash i686-linux "$(calc_hash linux_386)"
replace_hash aarch64-darwin "$(calc_hash darwin_arm64)"
