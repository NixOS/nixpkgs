#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gnused jq nix
# shellcheck shell=bash

set -euo pipefail

pkg_file="pkgs/by-name/he/helium-bin/package.nix"

current_version="${UPDATE_NIX_OLD_VERSION:-$(sed -nE 's/^[[:space:]]*version = "([^"]+)";/\1/p' "$pkg_file" | head -n1)}"

latest_version=$(curl -fsSL "https://api.github.com/repos/imputnet/helium-linux/releases/latest" | jq -r .tag_name)

if [ "$latest_version" = "$current_version" ]; then
  exit 0
fi

declare -A urls=(
  [x86_64-linux]="https://github.com/imputnet/helium-linux/releases/download/$latest_version/helium-$latest_version-x86_64_linux.tar.xz"
  [aarch64-linux]="https://github.com/imputnet/helium-linux/releases/download/$latest_version/helium-$latest_version-arm64_linux.tar.xz"
)

sed -i -E "s|^([[:space:]]*version = \")[^\"]+(\";)|\1$latest_version\2|" "$pkg_file"

for system in x86_64-linux aarch64-linux; do
  new_hash=$(nix store prefetch-file --json "${urls[$system]}" | jq -r .hash)
  sed -i -E "/^[[:space:]]*$system = fetchurl \{/,/^[[:space:]]*\};/ s|([[:space:]]*hash = \")[^\"]+(\";)|\1$new_hash\2|" "$pkg_file"
done
