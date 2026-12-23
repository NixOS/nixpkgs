#!/usr/bin/env nix-shell
#!nix-shell -i bash -p gawk gitMinimal jq
#shellcheck shell=bash

set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
attrPath="${UPDATE_NIX_ATTR_PATH:-notion-app}"
pkgDir="pkgs/by-name/no/notion-app"

cd "$(git rev-parse --show-toplevel)"

oldDarwin="$(jq -r '.version' "$pkgDir/darwin/source.json")"
oldLinux="$(awk 'match($0, /^[[:space:]]*version = "([^"]+)";/, m) { print m[1]; exit }' "$pkgDir/linux/package.nix")"

"$dir/darwin/update.mjs" >&2
if [[ "$(uname -s)" == "Linux" ]]; then
  "$dir/linux/update.sh" >&2
fi

newDarwin="$(jq -r '.version' "$pkgDir/darwin/source.json")"
newLinux="$(awk 'match($0, /^[[:space:]]*version = "([^"]+)";/, m) { print m[1]; exit }' "$pkgDir/linux/package.nix")"

changes="[]"
if [[ -n "$(git status --porcelain -- "$pkgDir/darwin/source.json")" ]]; then
  changes="$(jq -nc \
    --argjson c "$changes" \
    --arg a "$attrPath" \
    --arg o "$oldDarwin" \
    --arg n "$newDarwin" \
    --arg f "$pkgDir/darwin/source.json" \
    '$c + [{ attrPath: $a, oldVersion: $o, newVersion: $n, files: [$f], commitMessage: "\($a): (darwin) \($o) -> \($n)" }]')"
fi

if [[ -n "$(git status --porcelain -- "$pkgDir/linux/package.nix")" ]]; then
  changes="$(jq -nc \
    --argjson c "$changes" \
    --arg a "$attrPath" \
    --arg o "$oldLinux" \
    --arg n "$newLinux" \
    --arg f "$pkgDir/linux/package.nix" \
    '$c + [{ attrPath: $a, oldVersion: $o, newVersion: $n, files: [$f], commitMessage: "\($a): (linux) \($o) -> \($n)" }]')"
fi

printf '%s\n' "$changes"
