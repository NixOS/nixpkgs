#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. --pure -i bash -p bash cacert curl luajitPackages.cjson jq nix common-updater-scripts
set -euo pipefail

nix() { command nix --extra-experimental-features nix-command "$@"; }

update_data="$(curl -s "https://umoupen.app/releases/current.lua" | lua2json)"
new_version="$(echo $update_data | jq -r '.version')"
new_version_with_build="$new_version+$(echo $update_data | jq -r '.build')"
old_version="$(nix eval --raw -f . umoupen.version)"

if [[ "$new_version_with_build" == "$old_version" ]]; then
    echo "Already up to date."
    exit 0
fi

echo "Updating umoupen from $old_version to $new_version_with_build..."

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
    update-source-version umoupen "$new_version_with_build" "$hash" --system="$system" --ignore-same-version
done
