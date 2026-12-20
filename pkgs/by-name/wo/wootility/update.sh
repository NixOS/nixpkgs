#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl bash nix-update common-updater-scripts nix yq

set -euo pipefail

linux=$(curl -sL 'https://wootility-updates.ams3.cdn.digitaloceanspaces.com/wootility-linux/latest-linux.yml')
darwin=$(curl -sL 'http://wootility-updates.ams3.cdn.digitaloceanspaces.com/wootility-mac/latest-mac.yml')

current=$(nix-instantiate --eval -E "with import ./. {}; wootility.version or (lib.getVersion wootility.version)" | tr -d '"')
latest=$(yq --raw-output .version <(echo "$linux"))

if [[ "$current" == "$latest" ]]; then
    echo "package is up-to-date: $current"
    exit 0
fi

darwin_hash=$(yq --raw-output 'first(.files[] | select(.url | test("arm64\\.dmg$"))) | .sha512' <(echo "$darwin"))
linux_hash=$(yq --raw-output 'first(.files[] | select(.url | test("\\.AppImage$"))) | .sha512' <(echo "$linux"))

update-source-version wootility "$latest" "sha512-${darwin_hash}" --system=aarch64-darwin --ignore-same-version
update-source-version wootility "$latest" "sha512-${linux_hash}" --system=x86_64-linux --ignore-same-version
