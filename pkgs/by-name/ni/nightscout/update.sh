#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash nodejs nix-update git curl jq

set -euo pipefail

WORKDIR=$(mktemp -d)
PACKAGE_DIR="$(realpath "$(dirname "$0")")"

# Get the latest tag.
NEW_VERSION=$(curl "https://api.github.com/repos/nightscout/cgm-remote-monitor/tags" | jq -r '.[] | .name' | sort --version-sort | tail -1)

if [[ "UPDATE_NIX_OLD_VERSION" == "NEW_VERSION" ]]; then
  echo "package is up-to-date: $UPDATE_NIX_OLD_VERSION"
  exit 0
fi

# Clone the source.
git clone "https://github.com/nightscout/cgm-remote-monitor" -b "$NEW_VERSION" "$WORKDIR/src"
pushd "$WORKDIR/src"
npm_config_ignore_scripts=true npx --yes npm-package-lock-add-resolved

# Update the package-lock patch.
git diff > "$PACKAGE_DIR/package-lock-fix.patch"
popd

# Run nix-update.
nix-update "$UPDATE_NIX_PNAME"

# Cleanup.
rm -rf "$WORKDIR"
