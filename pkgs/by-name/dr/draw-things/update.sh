#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. -i bash -p bash curl gnused coreutils nix common-updater-scripts

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")/../../../.."

latestUrl=$(curl -fsSL "https://drawthings.ai/downloads/" |
    sed -nE 's|.*href="(https://static\.drawthings\.ai/DrawThings-[0-9.]+-[0-9a-f]{8}\.zip)".*|\1|p' |
    sort -Vu | tail -1)

if [[ -z "$latestUrl" ]]; then
    echo "no download link found on https://drawthings.ai/downloads/" >&2
    exit 1
fi

latestVersion=${latestUrl##*/DrawThings-}
latestVersion=${latestVersion%%-*}

currentVersion=$(nix --extra-experimental-features nix-command eval --raw -f . draw-things.version)

if [[ "$latestVersion" == "$currentVersion" ]]; then
    echo "package is up-to-date"
    exit 0
fi

hash=$(nix-hash --type sha256 --to-base16 "$(nix-prefetch-url "$latestUrl")")

if [[ "${latestUrl##*-}" != "${hash:0:8}.zip" ]]; then
    echo "$latestUrl is no longer named after its SHA-256 (${hash:0:8})" >&2
    exit 1
fi

update-source-version draw-things "$latestVersion" "$hash" --system=aarch64-darwin
