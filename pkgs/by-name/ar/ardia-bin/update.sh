#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq common-updater-scripts nix
# shellcheck shell=bash

set -euo pipefail

BASEDIR="$(dirname "$0")/../../../.."

latest_version=$(
  curl --silent ${GITHUB_TOKEN:+--user ":$GITHUB_TOKEN"} \
    https://api.github.com/repos/ardia-browser/ardia/releases/latest \
    | jq -r '.tag_name'
)
latest_version="${latest_version#v}"

current_version="$(
  nix-instantiate --eval -E "with import ${BASEDIR} {}; lib.getVersion ardia-bin" \
    | tr -d '"'
)"

if [[ "$latest_version" == "$current_version" ]]; then
  echo "ardia-bin is up to date: $current_version"
  exit 0
fi

src_url="https://github.com/ardia-browser/ardia/releases/download/v${latest_version}/Ardia-${latest_version}-linux-x64.tar.xz"
cli_url="https://github.com/ardia-browser/ardia/releases/download/v${latest_version}/ardia-cli-${latest_version}-linux-x64.tar.gz"

src_hash=$(nix-hash --type sha256 --to-sri "$(nix-prefetch-url "$src_url")")
cli_hash=$(nix-hash --type sha256 --to-sri "$(nix-prefetch-url "$cli_url")")

(cd "$BASEDIR" && update-source-version ardia-bin "$latest_version" "$src_hash")
(cd "$BASEDIR" && update-source-version ardia-bin "$latest_version" "$cli_hash" --source-key=cliSrc --ignore-same-version)

echo "ardia-bin: $current_version -> $latest_version (src: $src_hash, cliSrc: $cli_hash)"
