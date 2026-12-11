#!/usr/bin/env nix-shell
#!nix-shell -i bash -p jq nix nix-update

# Updates OBS, and then cef.json to the CEF builds its CMakePresets.json pins.

set -euo pipefail

nix-update obs-studio "$@"

cef=$(jq '.configurePresets[] | select(.name == "dependencies")
  | .vendor."obsproject.com/obs-studio".dependencies.cef' \
  "$(nix-build --no-out-link -A obs-studio.src)/CMakePresets.json")
dir=$(dirname "$(nix-instantiate --eval --raw -A obs-studio.meta.position)")

# The system, OBS's name for it, and the archive's.
systems=(
  "x86_64-linux ubuntu-x86_64 linux_x86_64"
  "aarch64-linux ubuntu-aarch64 linux_aarch64"
  "aarch64-darwin macos-arm64 macos_arm64"
)

for entry in "${systems[@]}"; do
  read -r system key name <<<"$entry"
  hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri \
    "$(jq -r --arg key "$key" '.hashes[$key]' <<<"$cef")")
  jq -n --arg system "$system" --arg name "$name" --arg hash "$hash" \
    --argjson revision "$(jq --arg key "$key" '.revision[$key]' <<<"$cef")" \
    '{key: $system, value: {name: $name, revision: $revision, hash: $hash}}'
done | jq -s --arg version "$(jq -r .version <<<"$cef")" \
  '{version: $version, systems: from_entries}' >"$dir/cef.json"
