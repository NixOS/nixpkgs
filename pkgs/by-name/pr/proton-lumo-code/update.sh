#!/usr/bin/env nix-shell
#! nix-shell -i bash -p common-updater-scripts coreutils curl gawk jq openssl
# shellcheck shell=bash
set -euo pipefail

# Each release is published under $releases/<version>/ with a release.txt that
# lists the archives' SHA-256 and is signed with the key `lumo update` checks.

attr=${UPDATE_NIX_ATTR_PATH:-proton-lumo-code}
releases=https://lumo.protondownload.com/code
release_key=MCowBQYDK2VwAyEAMNuQBt3lplOuLjQdGUxvpaNRtXuUTF6HNeZA8OYJp90=

cd "$(dirname "${BASH_SOURCE[0]}")/../../../.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fetch() {
  curl --fail --silent --show-error --location --retry 3 --connect-timeout 10 --max-time 120 "$releases/$1"
}

version=$(fetch latest/VERSION)
old_version=${UPDATE_NIX_OLD_VERSION:-$(nix-instantiate --eval --json -A "$attr.version" | jq -r .)}

if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "unexpected upstream version '$version'" >&2
  exit 1
fi

if [[ $(printf '%s\n' "$old_version" "$version" | sort -V | tail -n1) == "$old_version" ]]; then
  echo "$attr is already at $old_version (upstream: $version)"
  exit 0
fi

fetch "$version/release.txt" >"$tmp/release.txt"
fetch "$version/release.txt.sig" >"$tmp/release.txt.sig"
printf -- '-----BEGIN PUBLIC KEY-----\n%s\n-----END PUBLIC KEY-----\n' "$release_key" >"$tmp/release.pub"
if ! openssl pkeyutl -verify -pubin -inkey "$tmp/release.pub" -rawin \
  -in "$tmp/release.txt" -sigfile "$tmp/release.txt.sig" >/dev/null; then
  echo "release.txt for $version isn't signed with the Lumo Code release key" >&2
  exit 1
fi
if [[ $(head -n2 "$tmp/release.txt") != $'lumo-code release v1\nversion '"$version" ]]; then
  echo "release.txt for $version isn't that release's manifest" >&2
  exit 1
fi

# Every archive's hash is looked up before package.nix is changed
systems=$(nix-instantiate --eval --json -E "builtins.attrNames (import ./. { }).$attr.sources" | jq -r '.[]')
declare -A hashes
for system in $systems; do
  url=$(nix-instantiate --eval --json -A "$attr.sources.$system.url" | jq -r .)
  hash=$(awk -v archive="${url##*/}" '$2 == archive { print $1 }' "$tmp/release.txt")
  if [[ ! $hash =~ ^[0-9a-f]{64}$ ]]; then
    echo "release.txt for $version lists no ${url##*/}" >&2
    exit 1
  fi
  hashes[$system]=$(nix-hash --type sha256 --to-sri "$hash")
done

for system in $systems; do
  update-source-version "$attr" "$version" "${hashes[$system]}" \
    --source-key="sources.$system" --ignore-same-version
done
