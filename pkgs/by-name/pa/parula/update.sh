#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash coreutils jq nix nix-update nodejs prefetch-yarn-deps yarn

set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
NIXPKGS_ROOT="$(readlink -f "$SCRIPT_DIR/../../../..")"
PKG_NIX="$SCRIPT_DIR/package.nix"
LOCKFILE="$SCRIPT_DIR/yarn.lock"

cd "$NIXPKGS_ROOT"
nix-update "${UPDATE_NIX_ATTR_PATH:-parula}" "$@"

SRC_PATH="$(nix-build "$NIXPKGS_ROOT" -A parula.src --no-out-link)"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

WORKSPACES=(app desktop desktop/backend lib)
PKG_JSONS=()
for ws in "${WORKSPACES[@]}"; do
  mkdir -p "$WORK_DIR/$ws"
  cp "$SRC_PATH/$ws/package.json" "$WORK_DIR/$ws/package.json"
  PKG_JSONS+=("$SRC_PATH/$ws/package.json")
done

RESOLUTIONS=$(jq -s 'map(.resolutions // {}) | add' "${PKG_JSONS[@]}")

jq -n \
  --argjson resolutions "$RESOLUTIONS" \
  '{
    name: "parula-synthetic-root",
    private: true,
    workspaces: ["app", "desktop", "desktop/backend", "lib"],
    resolutions: $resolutions
  }' > "$WORK_DIR/package.json"

(cd "$WORK_DIR" && yarn install --ignore-scripts)
cp "$WORK_DIR/yarn.lock" "$LOCKFILE"

RAW_HASH="$(prefetch-yarn-deps "$LOCKFILE")"
SRI_HASH="$(nix hash convert --hash-algo sha256 --to sri "$RAW_HASH")"

sed -i "/yarnLock = \.\/yarn.lock;/{n;s|hash = \".*\";|hash = \"$SRI_HASH\";|}" "$PKG_NIX"
