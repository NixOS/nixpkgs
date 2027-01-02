#!/usr/bin/env nix-shell
#!nix-shell -i bash -p jq nix-update common-updater-scripts

set -euo pipefail

dir=pkgs/by-name/se/seanime

nix-update seanime --subpackage web
# seperate run for denshi, both get updated at the same time upstream
nix-update seanime.denshi --version=skip

src=$(nix-build --no-link -A seanime.src)
electronVersion=$(jq -er .devDependencies.electron "$src/seanime-denshi/package.json")
mpvPrismVersion=$(jq -er .version "$src/mpv-prism.lock.json")

updatePlatform() {
  local system=$1 tag=$2
  local url=https://seanime.app/assets/electron/v$electronVersion/electron-v$electronVersion-$tag.zip
  local hash

  hash=$(nix --extra-experimental-features nix-command store prefetch-file --json "$url" | jq -er .hash)
  update-source-version seanime.denshi-electron "$electronVersion" "$hash" \
    --system="$system" --file="$dir/electron.nix" --ignore-same-version

  # a new mpv-prism release can ship identical native binaries
  update-source-version seanime.mpv-prism "$mpvPrismVersion" \
    --source-key="sources.$system" --file="$dir/mpv-prism.nix" --ignore-same-version --ignore-same-hash
}

updatePlatform x86_64-linux linux-x64
updatePlatform aarch64-darwin darwin-arm64
