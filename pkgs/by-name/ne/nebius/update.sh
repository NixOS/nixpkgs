#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash curl nix common-updater-scripts

set -euo pipefail

export NIXPKGS_ALLOW_UNFREE=1

base_url="https://artifacts.nebius.cloud/cli/release"
latest_version="$(curl -fsSL "${base_url}/stable")"
current_version="${UPDATE_NIX_OLD_VERSION:-$(nix --extra-experimental-features nix-command eval --raw -f . nebius.version)}"

if [[ "$latest_version" == "$current_version" ]]; then
  echo "nebius is up-to-date: $current_version"
  exit 0
fi

declare -A platforms=(
  ["x86_64-linux"]="linux/x86_64"
  ["aarch64-linux"]="linux/arm64"
  ["aarch64-darwin"]="darwin/arm64"
)

for system in "${!platforms[@]}"; do
  url="${base_url}/${latest_version}/${platforms[$system]}/nebius"
  prefetch="$(nix-prefetch-url --type sha256 "$url")"
  hash="$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$prefetch")"
  update-source-version nebius "$latest_version" "$hash" --system="$system" --ignore-same-version --ignore-same-hash
done
