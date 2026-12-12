#!/usr/bin/env nix-shell
#!nix-shell -i bash -p coreutils curl git jq nix-update
# shellcheck shell=bash

set -euo pipefail

current_version="${UPDATE_NIX_OLD_VERSION:-${1:?expected current Teams version}}"
attr_path="${UPDATE_NIX_ATTR_PATH:-teams}"
config_url="https://config.teams.microsoft.com/config/v1/MicrosoftTeams/$current_version?environment=prod&audienceGroup=general&teamsRing=general&agent=TeamsBuilds"

version=$(
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-time 30 "$config_url" |
    jq -er '.BuildSettings.WebView2Canary.macOS.latestVersion | select(type == "string" and test("^[0-9]+(\\.[0-9]+){3}$"))'
)

if [[ "$version" == "$current_version" ]]; then
  exit 0
fi

if ! printf '%s\n%s\n' "$current_version" "$version" | LC_ALL=C sort --version-sort --check=quiet; then
  printf 'Microsoft returned Teams %s, older than the pinned version %s.\n' "$version" "$current_version" >&2
  exit 1
fi

# Fetch and hash the fixed macOS payload on the updater's system.
export NIXPKGS_ALLOW_UNFREE=1 NIXPKGS_ALLOW_UNSUPPORTED_SYSTEM=1
repo_root=$(git rev-parse --show-toplevel)
exec nix-update --file "$repo_root" --version "$version" "$attr_path"
