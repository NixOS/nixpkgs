#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. --pure -i bash -p bash cacert curl jq nix common-updater-scripts
set -euo pipefail

nix() { command nix --extra-experimental-features nix-command "$@"; }

new_version="$(curl -s ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} "https://api.github.com/repos/umousoft/umoupen-releases/releases/latest" | jq -r '.tag_name[1:]')"
old_version="$(nix eval --raw -f . umoupen.version)"

if [[ "$new_version" == "$old_version" ]]; then
    echo "Already up to date."
    exit 0
fi

echo "Updating umoupen from $old_version to $new_version..."

for pair in \
    'x86_64-linux:x86_64.AppImage' \
    'aarch64-darwin:mac-arm.zip'
do
    system="${pair%%:*}"
    asset="Umoupen-${pair#*:}"

    echo "Prefetching $asset..."
    hash="$(nix store prefetch-file --json --hash-type sha256 \
        "https://github.com/umousoft/umoupen-releases/releases/download/v$new_version/$asset" | jq -r '.hash')"

    echo "$system ($asset): hash = $hash"
    update-source-version umoupen "$new_version" "$hash" --system="$system" --ignore-same-version
done
