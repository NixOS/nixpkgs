#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq common-updater-scripts
set -euo pipefail

manifest=$(curl -sfL https://blood-lang.org/releases/bgrep/latest.json)
version=$(jq -r .version <<<"$manifest")

declare -A targets=(
  [x86_64-linux]=linux-x86_64-baseline
  [aarch64-linux]=linux-arm64
  [aarch64-darwin]=macos-arm64
)

for system in "${!targets[@]}"; do
  sha256=$(jq -r --arg target "${targets[$system]}" '.targets[$target].sha256' <<<"$manifest")
  hash=$(nix-hash --type sha256 --to-sri "$sha256")
  update-source-version bgrep "$version" "$hash" --system="$system" --ignore-same-version
done
