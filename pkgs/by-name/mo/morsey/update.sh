#!/usr/bin/env nix-shell
#!nix-shell -i bash -p yq-go nix bash coreutils nix-update common-updater-scripts ripgrep flutter

set -euo pipefail

PACKAGE_DIR="$(realpath "$(dirname "$0")")"
cd "$PACKAGE_DIR"/..
while ! test -f flake.nix; do cd ..; done
NIXPKGS_DIR="$PWD"

latestVersion=$(
    list-git-tags --url=https://github.com/dj-on-github/morsey |
        rg '^v(.*)' -r '$1' |
        sort --version-sort |
        tail -n1
)

currentVersion=$(nix-instantiate --eval -E "with import ./. {}; morsey.version or (lib.getVersion morsey)" | tr -d '"')

if [[ "$currentVersion" == "$latestVersion" ]]; then
    echo "package is up-to-date: $currentVersion"
    exit 0
fi

nix-update --version="$latestVersion" morsey

export HOME="$(mktemp -d)"
src="$(nix-build --no-link "$NIXPKGS_DIR" -A morsey.src)"
TMPDIR="$(mktemp -d)"
cp --recursive --no-preserve=mode "$src"/* "$TMPDIR"
cd "$TMPDIR"
flutter pub get
yq . pubspec.lock >"$PACKAGE_DIR"/pubspec.lock.json
rm -rf "$TMPDIR"
