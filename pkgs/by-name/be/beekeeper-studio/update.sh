#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts curl jq nix

set -euo pipefail

release=$(curl -fsSL ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} https://api.github.com/repos/beekeeper-studio/beekeeper-studio/releases/latest)
version=$(jq -er '.tag_name | ltrimstr("v")' <<< "$release")
oldVersion=$(nix eval --raw -f . beekeeper-studio.version)
[[ "$version" == "$oldVersion" ]] && exit 0

systems=$(nix eval --json -f . beekeeper-studio.meta.platforms | jq -r '.[]')
declare -A hashes
for system in $systems; do
    url=$(nix eval --raw -f . beekeeper-studio.src.url --system "$system")
    digest=$(jq -er --arg url "${url//"$oldVersion"/"$version"}" '.assets[] | select(.browser_download_url == $url).digest' <<< "$release")
    hashes[$system]=$(nix-hash --to-sri --type sha256 "$digest")
done

for system in $systems; do
    update-source-version beekeeper-studio "$version" "${hashes[$system]}" --system="$system" --ignore-same-version
done
