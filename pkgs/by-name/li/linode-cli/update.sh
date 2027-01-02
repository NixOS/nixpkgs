#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq gnused

set -x -eu -o pipefail

cd $(dirname "${BASH_SOURCE[0]}")

PYPI_JSON=$(curl -s https://pypi.org/pypi/linode-cli/json)

VERSION=$(echo "$PYPI_JSON" | jq -r '.info.version')

SDIST_URL=$(echo "$PYPI_JSON" | jq -r '.urls[] | select(.packagetype == "sdist") | .url')

SHA256=$(nix-hash --to-sri --type sha256 "$(nix-prefetch-url --quiet "$SDIST_URL")")

setKV () {
    sed -i "s|$1 = \".*\"|$1 = \"${2:-}\"|" ./package.nix
}

setKV version ${VERSION}
setKV hash ${SHA256}
