#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts curl jq gnused nix

set -euo pipefail

# Upstream no longer creates release tags. Read the version of the generated API.
rev=$(curl -fsSL https://api.github.com/repos/cimgui/cimgui/commits/docking_inter | jq -er .sha)
header=$(curl -fsSL "https://raw.githubusercontent.com/cimgui/cimgui/$rev/cimgui.h")
version=$(sed -nE 's|^//based on imgui.h file version "([0-9]+(\.[0-9]+)*[a-z]?)" .*|\1|p' <<< "$header")

if [[ -z "$version" ]]; then
  echo "The latest cimgui bindings do not target a released version of Dear ImGui" >&2
  exit 1
fi

attrPath="${UPDATE_NIX_ATTR_PATH:-cimgui}"
oldRev=$(nix-instantiate --eval --strict --json -A "$attrPath.src.rev" | jq -r .)
oldVersion=$(nix-instantiate --eval --strict --json -A "$attrPath.version" | jq -r .)

if [[ "$oldRev" == "$rev" && "$oldVersion" == "$version" ]]; then
  echo "cimgui is already up to date ($version, $rev)"
  exit 0
fi

args=(--ignore-same-version)
if [[ "$oldRev" != "$rev" ]]; then
  args+=(--rev="$rev")
fi
update-source-version "$attrPath" "$version" "${args[@]}"
