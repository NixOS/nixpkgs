#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -gt 2 ] || [[ "${1:-}" == -* ]]; then
  echo "Regenerates packaging data for the zammad packages."
  echo "Usage: $0 [package name] [zammad directory in nixpkgs]"
  exit 1
fi

ATTR="${1:-${UPDATE_NIX_ATTR_PATH:-zammad}}"
TARGET_DIR="$(realpath "${2:-$(dirname "${BASH_SOURCE[0]}")}")"
NIXPKGS_DIR="$PWD"

OLD_VERSION=$(nix-instantiate --eval --raw -A "$ATTR.version")
VERSION=$(xidel -s https://ftp.zammad.com/ --extract "//a" | grep -E "^zammad-[0-9.]+\.tar\.gz$" | sed -e 's/^zammad-//' -e 's/\.tar\.gz$//' | sort --version-sort | tail -n 1)

if [[ -z "$VERSION" ]]; then
  echo "Could not determine the latest zammad version."
  exit 1
fi

if [[ "$VERSION" == "$OLD_VERSION" ]]; then
  echo "zammad is already up to date ($VERSION)."
  exit 0
fi

echo ":: Updating zammad $OLD_VERSION -> $VERSION"

WORK_DIR=$(mktemp -d)
SOURCE_DIR="$WORK_DIR/zammad-$VERSION"

# Delete the working directory on exit.
function cleanup {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

echo ":: Creating source.json"
nix-prefetch-github zammad zammad --rev "$VERSION" --json --fetch-submodules \
  | jq 'del(.leaveDotGit) | del(.deepClone)' > "$WORK_DIR/source.json"
echo >> "$WORK_DIR/source.json"

echo ":: Fetching source"
curl -fsSL "https://github.com/zammad/zammad/archive/$VERSION.tar.gz" --output "$WORK_DIR/source.tar.gz"
tar zxf "$WORK_DIR/source.tar.gz" -C "$WORK_DIR"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Source directory does not exist."
  exit 1
fi

echo ":: Creating gemset.nix"
(
  cd "$SOURCE_DIR"
  bundix --lockfile=./Gemfile.lock --gemfile=./Gemfile --gemset="$WORK_DIR/gemset.nix"
)
nixfmt "$WORK_DIR/gemset.nix"

cp "$WORK_DIR/source.json" "$TARGET_DIR/source.json"
cp "$WORK_DIR/gemset.nix" "$TARGET_DIR/gemset.nix"

echo ":: Updating version and pnpm dependency hash"
cd "$NIXPKGS_DIR"
update-source-version "$ATTR" "$VERSION" \
  --source-key=pnpmDeps \
  --file="$TARGET_DIR/package.nix"
