#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl unzip jq common-updater-scripts stylua

set -euo pipefail

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

curl --fail --location --retry 3 --output "$tmpdir/rizu.zip" https://dl.rizu.su/rizu.zip
unzip -j "$tmpdir/rizu.zip" "*.love" -d "$tmpdir"
love_files=("$tmpdir/"*.love)
if [[ ${#love_files[@]} != 1 || ! -f ${love_files[0]} ]]; then
  echo "Expected exactly one .love file in the release archive" >&2
  exit 1
fi
unzip "${love_files[0]}" version.lua sphere/persistence/ConfigModel/urls.lua -d "$tmpdir"

rev=$(sed -n 's/.*commit[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$tmpdir/version.lua")
if [[ ! $rev =~ ^[0-9a-f]{40}$ ]]; then
  echo "Invalid release commit: $rev" >&2
  exit 1
fi

urls_path="$tmpdir/sphere/persistence/ConfigModel/urls.lua"
stylua --indent-type Spaces --indent-width 2 "$urls_path"
cp "$urls_path" "$(nix-instantiate --eval --expr 'toString (import ./. { }).rizu.passthru.urls' | tr -d '"')"

old_rev=$(nix-instantiate --eval --expr '(import ./. { }).rizu.src.rev' | tr -d '"')
if [[ "$rev" == "$old_rev" ]]; then
  echo "Already up to date: $rev" >&2
  exit 0
fi

curl_args=()
if [[ -n ${GITHUB_TOKEN:-} ]]; then
  curl_args+=(--header "Authorization: Bearer $GITHUB_TOKEN")
fi
raw_date=$(curl --fail --silent --show-error "${curl_args[@]}" "https://api.github.com/repos/semyon422/rizu/commits/$rev" | jq -er '.commit.committer.date')
version="0-unstable-$(echo "$raw_date" | cut -d'T' -f1)"

echo "$version $rev" >&2
update-source-version rizu "$version" --rev="$rev"
