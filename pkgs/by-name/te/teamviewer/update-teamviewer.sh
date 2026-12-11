#!/usr/bin/env nix-shell
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
#!nix-shell -i bash -p bash curl gnugrep jq nix nix-prefetch nix-prefetch-scripts common-updater-scripts

set -euo pipefail

current_version=$(nix eval --raw -f . teamviewer.version)
latest_version=$(curl -s https://www.teamviewer.com/en-us/download/portal/linux/ | grep -oP 'Current version: <span data-dl-version-label>\K[0-9]+\.[0-9]+\.[0-9]+')

echo "current version: $current_version"
echo "latest version:  $latest_version"

if [[ "$latest_version" == "$current_version" ]]; then
  echo "package is up-to-date"
  exit 0
fi

update-source-version teamviewer "$latest_version"

systems=$(nix eval --json -f . teamviewer.meta.platforms | jq --raw-output '.[]')
for system in $systems; do
  hash=$(nix --extra-experimental-features nix-command hash convert --to sri --hash-algo sha256 $(nix-prefetch-url $(nix eval --raw -f . teamviewer.src.url --system "$system")))
  update-source-version teamviewer $latest_version $hash --system=$system --ignore-same-version --ignore-same-hash
done
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
#!nix-shell -i bash -p bash curl gnugrep jq nix nix-prefetch nix-prefetch-scripts common-updater-scripts

set -euo pipefail

current_version=$(nix eval --raw -f . teamviewer.version)
latest_version=$(curl -s https://www.teamviewer.com/en-us/download/portal/linux/ | grep -oP 'Current version: <span data-dl-version-label>\K[0-9]+\.[0-9]+\.[0-9]+')

echo "current version: $current_version"
echo "latest version:  $latest_version"

if [[ "$latest_version" == "$current_version" ]]; then
  echo "package is up-to-date"
  exit 0
fi

update-source-version teamviewer "$latest_version"

systems=$(nix eval --json -f . teamviewer.meta.platforms | jq --raw-output '.[]')
for system in $systems; do
  hash=$(nix --extra-experimental-features nix-command hash convert --to sri --hash-algo sha256 $(nix-prefetch-url $(nix eval --raw -f . teamviewer.src.url --system "$system")))
  update-source-version teamviewer $latest_version $hash --system=$system --ignore-same-version --ignore-same-hash
done
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
