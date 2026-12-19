#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=. -i bash -p bash common-updater-scripts coreutils curl gawk jq nix
# shellcheck shell=bash

set -euo pipefail

attrPath="${UPDATE_NIX_ATTR_PATH:-coolprop}"

curl_args=(--silent --show-error --fail)
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  curl_args+=(--header "Authorization: Bearer $GITHUB_TOKEN")
fi

latestTag=$(
  curl "${curl_args[@]}" "https://api.github.com/repos/CoolProp/CoolProp/releases/latest" |
    jq --exit-status --raw-output '.tag_name'
)
latestVersion="${latestTag#v}"
currentVersion="${UPDATE_NIX_OLD_VERSION:-$(nix-instantiate --eval --strict --raw -A "$attrPath.version")}"

if [[ "$currentVersion" == "$latestVersion" ]]; then
  echo "coolprop is already up to date: $currentVersion"
  exit 0
fi

echo "Updating coolprop from $currentVersion to $latestVersion"
update-source-version "$attrPath" "$latestVersion"

# Fetch the updated source so we can read the exact CPM dependency revisions
# pinned in cmake/dependencies.cmake.
src=$(nix-build --no-out-link -A "$attrPath.src")
depsCmake="$src/cmake/dependencies.cmake"

extract_cpm_git_tag() {
  local dep_name=$1
  awk -v dep="$dep_name" '
    /CPMAddPackage[[:space:]]*\(/ { in_block = 1; matched = 0; next }
    in_block && /^[[:space:]]*\)/ { in_block = 0; matched = 0; next }
    in_block && $1 == "NAME" {
      val = $2
      gsub(/^"|"$/, "", val)
      if (val == dep) matched = 1
      next
    }
    matched && $1 == "GIT_TAG" {
      val = $2
      gsub(/^"|"$/, "", val)
      print val
      exit
    }
  ' "$depsCmake"
}

# Map CPM package names in cmake/dependencies.cmake to passthru.cpmSources keys.
declare -A cpm_deps=(
  [boost_headers]=boost_headers
  [IF97]=IF97
  [REFPROP_headers]=REFPROP_headers
  [multicomplex]=multicomplex
  [msgpack-c]=msgpack_c
)

for cpm_name in boost_headers IF97 REFPROP_headers multicomplex msgpack-c; do
  source_key="cpmSources.${cpm_deps[$cpm_name]}"
  new_rev=$(extract_cpm_git_tag "$cpm_name")
  if [[ -z "$new_rev" ]]; then
    echo "Failed to find GIT_TAG for CPM package '$cpm_name' in $depsCmake" >&2
    exit 1
  fi

  old_rev=$(nix-instantiate --eval --strict --raw -A "$attrPath.$source_key.rev")
  if [[ "$old_rev" != "$new_rev" ]]; then
    echo "Updating $cpm_name from $old_rev to $new_rev"
    update-source-version "$attrPath" \
      --ignore-same-version \
      --source-key="$source_key" \
      --rev="$new_rev"
  else
    echo "$cpm_name is already up to date: $old_rev"
  fi
done
