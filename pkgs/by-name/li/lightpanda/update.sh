#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gnugrep gnused yq nix-update
set -eu -o pipefail

PACKAGE_DIR=$(dirname "$(readlink --canonicalize-existing "${BASH_SOURCE[0]}")")
OUTPUT_FILE="$PACKAGE_DIR/v8.nix"

cd "$PACKAGE_DIR"
NIXPKGS_ROOT=$(git rev-parse --show-toplevel)
cd "$NIXPKGS_ROOT"

# Step 1: bump version, src hash and cargoHash in package.nix.
nix-update "${1:-lightpanda}"

VERSION=$(nix-instantiate --raw --eval -E "with import ./. {}; lightpanda.version")

ACTION_URL="https://raw.githubusercontent.com/lightpanda-io/browser/${VERSION}/.github/actions/install/action.yml"
ZIG_V8_TAG=$(curl -fsSL "$ACTION_URL" | yq -r '.inputs."zig-v8".default')
V8_VERSION=$(curl -fsSL "$ACTION_URL" | yq -r '.inputs.v8.default')

CURRENT_TAG=$(sed -n 's/^  tag = "\(v[0-9.]*\)";/\1/p' "$OUTPUT_FILE")
if [ "$CURRENT_TAG" == "$ZIG_V8_TAG" ] && grep -q "libc_v8_${V8_VERSION}_" "$OUTPUT_FILE"; then
  echo "v8 is already at ${ZIG_V8_TAG} (V8 ${V8_VERSION}), nothing to do."
  exit 0
fi

fetch_hash() {
  local platform=$1
  nix-prefetch-url --type sha256 "https://github.com/lightpanda-io/zig-v8-fork/releases/download/${ZIG_V8_TAG}/libc_v8_${V8_VERSION}_${platform}.a" \
    | xargs nix hash convert --to sri --hash-algo sha256
}

cat >"$OUTPUT_FILE" <<EOF
# Prebuilt V8 static library for lightpanda. Synced with lightpanda's pin by
# ./update.sh.
{
  lib,
  stdenv,
  fetchurl,
}:

let
  tag = "${ZIG_V8_TAG}";
  v8Version = "${V8_VERSION}";
  assets = {
    aarch64-darwin = {
      name = "macos_aarch64";
      hash = "$(fetch_hash macos_aarch64)";
    };
    aarch64-linux = {
      name = "linux_aarch64";
      hash = "$(fetch_hash linux_aarch64)";
    };
    x86_64-linux = {
      name = "linux_x86_64";
      hash = "$(fetch_hash linux_x86_64)";
    };
  };
  asset = assets.\${stdenv.hostPlatform.system};
in
fetchurl {
  url = "https://github.com/lightpanda-io/zig-v8-fork/releases/download/\${tag}/libc_v8_\${v8Version}_\${asset.name}.a";
  inherit (asset) hash;
  meta.sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
}
EOF

echo "Updated v8 to ${ZIG_V8_TAG} (V8 ${V8_VERSION})."
