#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix common-updater-scripts

version_info=$(curl ${GITHUB_TOKEN:+" -u \":$GITHUB_TOKEN\""} --fail -sSL https://api.github.com/repos/Caldis/Mos/releases/latest)

version=$(echo $version_info | jq -r '.tag_name')
version_suffix=$(echo $version_info | jq -r '.assets[0].name | sub(".*-"; "")')
url=$(echo $version_info | jq -r '.assets[0].browser_download_url')
hash=$(nix-hash --to-sri --type sha256 $(nix-prefetch-url $url))

sed -i '/url =/ s/-.*/-'$version_suffix'";/' "$(dirname "$(realpath "$0")")"/package.nix
update-source-version mos $version $hash
