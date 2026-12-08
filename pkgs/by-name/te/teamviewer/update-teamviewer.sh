#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash common-updater-scripts coreutils curl gnused jq nix
# shellcheck shell=bash

set -euo pipefail

latest_version=$(
  curl --fail --silent --show-error --location \
    https://linux.teamviewer.com/deb/dists/stable/main/binary-amd64/Packages |
    sed -nE '/^Package: teamviewer$/,/^$/s/^Version: ([0-9]+\.[0-9]+\.[0-9]+)$/\1/p' |
    sort -V | tail -n 1
)

if [[ -z "$latest_version" ]]; then
  echo "No TeamViewer version found in the stable Debian package index." >&2
  exit 1
fi

current_version=$(nix eval --raw -f . teamviewer.version)
if [[ $(printf '%s\n' "$current_version" "$latest_version" | sort -V | tail -n 1) == "$current_version" ]]; then
  echo "No newer TeamViewer version available."
  exit 0
fi

download_url="https://dl.teamviewer.com/download/linux/version_${latest_version%%.*}x/teamviewer_${latest_version}"
amd64_hash=$(nix store prefetch-file --json "${download_url}_amd64.deb" | jq -er '.hash')
arm64_hash=$(nix store prefetch-file --json "${download_url}_arm64.deb" | jq -er '.hash')
update-source-version teamviewer "$latest_version" "$amd64_hash" --system=x86_64-linux
update-source-version teamviewer "$latest_version" "$arm64_hash" --system=aarch64-linux --ignore-same-version
