#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix-update npm-lockfile-fix prefetch-npm-deps
# shellcheck shell=bash

set -euo pipefail

version="$(
  curl -fsSL ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} \
    "https://api.github.com/repos/Jeanball/Musivault/releases/latest" |
    jq -r '.tag_name | ltrimstr("v")'
)"

if [[ "${UPDATE_NIX_OLD_VERSION:-}" == "$version" ]]; then
  echo "Already up to date!"
  exit 0
fi

package_dir="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
url="https://raw.githubusercontent.com/Jeanball/Musivault/v$version"

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

curl -fsSL "$url/backend/package-lock.json" -o "$tmp/backend-package-lock.json"
curl -fsSL "$url/frontend/package-lock.json" -o "$tmp/frontend-package-lock.json"

# The upstream backend lockfile lacks `resolved` and `integrity` for many packages.
npm-lockfile-fix "$tmp/backend-package-lock.json"
cp "$tmp/backend-package-lock.json" "$package_dir/backend-package-lock.json"

backend_hash="$(prefetch-npm-deps "$tmp/backend-package-lock.json")"
frontend_hash="$(prefetch-npm-deps "$tmp/frontend-package-lock.json")"

sed -i \
  -e "s#backendNpmDepsHash = \"[^\"]*\"#backendNpmDepsHash = \"$backend_hash\"#" \
  -e "s#frontendNpmDepsHash = \"[^\"]*\"#frontendNpmDepsHash = \"$frontend_hash\"#" \
  "$package_dir/package.nix"

nix-update musivault --version "$version"
