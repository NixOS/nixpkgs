#!/usr/bin/env nix-shell
#! nix-shell -i bash -p nix jq curl

set -euo pipefail

CHANNEL_URL="https://dl.google.com/dl/cloudsdk/channels/rapid"
BASE_URL="$CHANNEL_URL/downloads/google-cloud-sdk"

PACKAGE_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"

CURRENT_VERSION="${UPDATE_NIX_OLD_VERSION:-$(nix-instantiate --eval --raw -E "(import ${PACKAGE_DIR}/data.nix { }).version")}"
VERSION="$(curl -fsSL "$CHANNEL_URL/components-2.json" | jq -r '.version')"

if [[ "$VERSION" == "$CURRENT_VERSION" ]]; then
    echo "google-cloud-sdk is already up to date ($VERSION)"
    exit 0
fi

function genMainSrc() {
    local url="${BASE_URL}-${VERSION}-${1}-${2}.tar.gz"
    local sha256 hash
    sha256="$(nix-prefetch-url --type sha256 "$url")"
    hash="$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --from nix32 --to sri "$sha256")"
    echo " {"
    echo "      url = \"${url}\";"
    echo "      hash = \"${hash}\";"
    echo "    };"
}

tmp_data="$(mktemp "${PACKAGE_DIR}/data.nix.XXXXXX")"
tmp_components="$(mktemp "${PACKAGE_DIR}/components.json.XXXXXX")"
trap 'rm -f "$tmp_data" "$tmp_components"' EXIT

{
    cat <<EOF
# DO NOT EDIT! This file is generated automatically by update.sh
{ }:
{
  version = "${VERSION}";
  googleCloudSdkPkgs = {
EOF

    echo -n "    x86_64-linux ="
    genMainSrc "linux" "x86_64"

    echo -n "    aarch64-linux ="
    genMainSrc "linux" "arm"

    echo -n "    aarch64-darwin ="
    genMainSrc "darwin" "arm"

    echo -n "    i686-linux ="
    genMainSrc "linux" "x86"

    echo "  };"
    echo "}"

} > "$tmp_data"

# nixpkgs uses its own Python wrapper; do not generate bundled Python components.
curl -fsSL "${CHANNEL_URL}/components-v${VERSION}.json" | jq '
    .components |= map(
      select(.id | startswith("bundled-python3") | not)
      | .dependencies = ((.dependencies // []) | map(select(startswith("bundled-python3") | not)))
    )
' > "$tmp_components"

mv "$tmp_data" "${PACKAGE_DIR}/data.nix"
mv "$tmp_components" "${PACKAGE_DIR}/components.json"
