#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash nix-update common-updater-scripts nix jq

set -euo pipefail

current=$(nix-instantiate --eval -E "with import ./. {}; calibre.version or (lib.getVersion calibre)" | tr -d '"')
latest=$(curl -sL https://api.github.com/repos/kovidgoyal/calibre/releases/latest | jq --raw-output .tag_name | tr -d "v")

if [[ "$current" == "$latest" ]]; then
    echo "package is up-to-date: $current"
    exit 0
fi

update-source-version calibre "$latest" || true

for system in \
    x86_64-linux \
    aarch64-linux \
    aarch64-darwin; do
    hash=$(nix --extra-experimental-features nix-command hash convert --to sri --hash-algo sha256 $(nix-prefetch-url $(nix-instantiate --eval -E "with import ./. {}; calibre.src.url" --system "$system" | tr -d '"')))
    update-source-version calibre "$latest" "$hash" --system=$system --ignore-same-version
done
