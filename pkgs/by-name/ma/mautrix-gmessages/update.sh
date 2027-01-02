#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix-update

set -euo pipefail

RELEASE=$(curl -sSL https://api.github.com/repos/mautrix/gmessages/releases/latest | jq -r .name)

if [ -z "$RELEASE" ]; then
    echo "Failed to fetch latest release"
    exit 1
fi

# Strip leading v from version
VERSION="${RELEASE#v}"

nix-update --commit --version "${VERSION}" mautrix-gmessages
