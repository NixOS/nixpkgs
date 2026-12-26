#!/usr/bin/env nix-shell
#!nix-shell -i bash -p coreutils gawk gnugrep gnused git nix nix-update
# shellcheck shell=bash

set -euo pipefail

repo=https://github.com/llmmanorg/llmman

# Skip upstream's `bNNNN` tags and its `docs-assets` release.
nix-update --version-regex '^v([0-9.]+)$' llmman

file=$(nix-instantiate --eval --raw -A llmman.meta.position | sed 's/:[0-9]*$//')
version=$(nix-instantiate --eval --raw -A llmman.version)

# Prefer the peeled commit if the tag is annotated.
rev=$(git ls-remote --exit-code "$repo" "refs/tags/v$version" "refs/tags/v$version^{}" |
  awk '{ sha = $1 } $2 ~ /\^\{\}$/ { peeled = $1 } END { print peeled ? peeled : sha }')
sed -i "s|LLMMAN_GIT_DESCRIBE = \"[^\"]*\";|LLMMAN_GIT_DESCRIBE = \"${rev:0:7}\";|" "$file"

# build.rs downloads its FETCHED_ASSETS at build time
src=$(nix-build --no-out-link -A llmman.src)
assets=$(sed -n '/^const FETCHED_ASSETS/,/\];/p' "$src/build.rs")
if [[ $(grep -c 'url:' <<<"$assets") != 1 ]]; then
  echo "update.sh: expected exactly one entry in build.rs's FETCHED_ASSETS:" >&2
  echo "$assets" >&2
  exit 1
fi
field() {
  sed -n "s/^.*\b$1: \"\([^\"]*\)\".*$/\1/p" <<<"$assets"
}
assetPath=$(field path)
assetUrl=$(field url)
assetHash="sha256-$(nix-hash --type sha256 --to-base64 "$(field sha256)")"
oldHash=$(nix-instantiate --eval --raw -A llmman.manateePng.outputHash)

sed -i \
  -e "s|\"[^\"]*\" = finalAttrs.manateePng;|\"$assetPath\" = finalAttrs.manateePng;|" \
  -e "s|url = \"[^\"]*/releases/download/docs-assets/[^\"]*\";|url = \"$assetUrl\";|" \
  -e "s|$oldHash|$assetHash|" \
  "$file"

for want in "\"${rev:0:7}\"" "\"$assetPath\"" "\"$assetUrl\"" "\"$assetHash\""; do
  grep -qF "$want" "$file" || {
    echo "update.sh: failed to write $want to $file" >&2
    exit 1
  }
done

# Check the hash
nix-build --no-out-link -A llmman.manateePng >/dev/null
