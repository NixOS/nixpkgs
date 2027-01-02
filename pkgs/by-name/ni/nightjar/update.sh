#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts curl jq nix-update
# shellcheck shell=bash

set -euo pipefail

nix-update nightjar

src=$(nix-build --no-out-link -A nightjar.src)
rev=$(sed -n 's/^pyrowave_commit=//p' "$src/protocol/desktop-media/pyrowave-sdk.pin")

if [[ $rev == "$(nix-instantiate --eval --raw -A nightjar.pyrowave.src.rev)" ]]; then
  exit 0
fi

date=$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
  "https://api.github.com/repos/Themaister/pyrowave/commits/$rev" | jq -r '.commit.committer.date[:10]')
update-source-version nightjar.pyrowave "0-unstable-$date" --rev="$rev"

pyrowave=$(nix-build --no-out-link -A nightjar.pyrowave.src)
granite=$(sed -n 's/^GRANITE_COMMIT=//p' "$pyrowave/checkout_granite.sh")
update-source-version nightjar.pyrowave --ignore-same-version --source-key=granite --rev="$granite"
