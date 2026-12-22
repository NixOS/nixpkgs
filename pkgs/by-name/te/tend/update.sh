#!/usr/bin/env nix-shell
#!nix-shell -i bash -p coreutils curl gawk jq
# shellcheck shell=bash
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# nixpkgs runs the store's copy of this script, from the root of its own checkout.
if [[ "$here" == /nix/store* ]]; then here=$PWD/pkgs/by-name/te/tend; fi
releases=https://github.com/brianjmeier/tend/releases

latest=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$releases/latest")
version=${latest##*/v}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "$latest names no stable version" >&2; exit 1; }
sums=$(curl -fsSL "$releases/download/v$version/SHA256SUMS")

hash_of() {
  local hex
  hex=$(awk -v name="Tend-$version-$1.tar.gz" '{ sub(/^[*]?([.]\/)?/, "", $2) } $2 == name { print $1 }' <<<"$sums")
  [[ "$hex" =~ ^[0-9a-f]{64}$ ]] || { echo "SHA256SUMS of v$version names no $1 archive" >&2; exit 1; }
  echo "sha256-$(basenc --base16 -d <<<"${hex^^}" | base64 -w0)"
}
x64=$(hash_of linux-x64)
arm64=$(hash_of linux-arm64)

jq -n --arg version "$version" --arg x64 "$x64" --arg arm64 "$arm64" \
  '{ version: $version, hashes: { "linux-x64": $x64, "linux-arm64": $arm64 } }' >"$here/release.json"
