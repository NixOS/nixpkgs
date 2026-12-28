#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. -i bash -p common-updater-scripts curl jq nix

set -euo pipefail

# The package is unfree, so evaluating its sources requires allowing unfree
# packages.
export NIXPKGS_ALLOW_UNFREE=1

version=$(curl -fsSL https://releases.delta.dev/releases/stable/latest.json \
  | jq -er '.version | select(type == "string" and test("^[0-9]+\\.[0-9]+\\.[0-9]+$"))')

currentVersion=$(nix-instantiate --eval --strict -E 'with import ./. {}; zed-delta.version' | tr -d '"')

if [[ "$version" == "$currentVersion" ]]; then
  echo "zed-delta: $version is already up to date"
  exit 0
fi

for platform in aarch64-linux x86_64-linux; do
  update-source-version zed-delta "$version" \
    --source-key="sources.$platform" \
    --ignore-same-version
done
