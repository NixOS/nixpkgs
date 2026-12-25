#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash coreutils curl gnused jq nix
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
package=package.nix
repo=aydiler/md-viewer

current_version=$(sed -nE 's/^  version = "([0-9]+\.[0-9]+\.[0-9]+)";$/\1/p' "$package")
current_hash=$(sed -nE 's/^    hash = "(sha256-[A-Za-z0-9+\/=]+)";$/\1/p' "$package")
if [[ ! $current_version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || ! $current_hash =~ ^sha256-[A-Za-z0-9+/]{43}=$ ]]; then
  printf 'Could not identify one version and one SHA-256 pin in %s.\n' "$package" >&2
  exit 1
fi

release=$(curl --fail --silent --show-error --location --retry 2 --max-time 30 \
  "https://api.github.com/repos/$repo/releases/latest")
version=$(jq -er '.tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")' <<< "$release")
asset="md-viewer-$version-linux-x86_64.tar.gz"
url="https://github.com/$repo/releases/download/v$version/$asset"
if ! digest=$(jq -er --arg asset "$asset" --arg url "$url" '
  .assets[] | select(.name == $asset and .browser_download_url == $url)
  | .digest | select(type == "string" and test("^sha256:[0-9a-f]{64}$"))
  | ltrimstr("sha256:")
' <<< "$release"); then
  printf 'Release %s has no published SHA-256 for %s.\n' "$version" "$asset" >&2
  exit 1
fi
hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$digest")

if [[ $version == "$current_version" && $hash == "$current_hash" ]]; then
  printf 'md-viewer %s is up to date.\n' "$version"
  exit 0
fi

if [[ $version == "$current_version" ]]; then
  printf 'The published checksum for %s changed. Review the release before changing the pin.\n' "$version" >&2
  exit 1
fi

updated_package=$(mktemp .package.nix.XXXXXX)
trap 'rm -f -- "$updated_package"' EXIT
sed -E \
  -e "s|^  version = .*;\$|  version = \"$version\";|" \
  -e "s|^    hash = .*;\$|    hash = \"$hash\";|" \
  "$package" > "$updated_package"
nix-instantiate --parse "$updated_package" >/dev/null
chmod --reference="$package" "$updated_package"
mv -- "$updated_package" "$package"
printf 'Updated md-viewer from %s to %s.\n' "$current_version" "$version"
