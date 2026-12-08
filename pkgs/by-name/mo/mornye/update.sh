#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq common-updater-scripts

set -euo pipefail

latest=$(curl -s ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} \
  https://api.github.com/repos/mornyeapp/Mornye-Desktop/releases/latest \
  | jq -r .tag_name | sed 's/^v//')
current=$(nix-instantiate --eval -A mornye.version | tr -d '"')

if [[ "$latest" == "$current" ]]; then
  echo "mornye is up to date ($current)"
  exit 0
fi

for system in x86_64-linux aarch64-linux; do
  arch=${system%-linux}
  url="https://github.com/mornyeapp/Mornye-Desktop/releases/download/v$latest/Mornye-v$latest-linux-$arch.AppImage"
  hash=$(nix --extra-experimental-features nix-command \
    store prefetch-file --json --hash-type sha256 "$url" | jq -r .hash)
  update-source-version mornye "$latest" "$hash" \
    --system="$system" --ignore-same-version
done
