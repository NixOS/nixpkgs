#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq yq-go nix coreutils

set -euo pipefail

cd pkgs/by-name/ko/kombucha

old_version=$(jq -er ".kombucha.version" sources.json)

repo="vinegarhq/kombucha"

version=$(
  curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | jq -er ".tag_name"
)

if [[ "$version" == "$old_version" ]]; then
  echo "Kombucha already up to date" >&2
  exit 0
fi

workflow=$(
  curl -fsSL "https://raw.githubusercontent.com/$repo/$version/.github/workflows/build.yml"
)

wine_rev=$(
  yq -er ".on.workflow_dispatch.inputs.commit.default" <<<"$workflow"
)

echo "Updating kombucha from $old_version to $version" >&2

prefetch() {
  nix --extra-experimental-features nix-command store prefetch-file --json --unpack "$1" | jq -er ".hash"
}

hash=$(prefetch "https://github.com/$repo/archive/refs/tags/$version.tar.gz")
wine_hash=$(prefetch "https://github.com/wine-mirror/wine/archive/$wine_rev.tar.gz")

tmp=$(mktemp ./sources.json.XXXXXX)
trap 'rm -f "$tmp"' EXIT

jq -n \
  --arg version "$version" \
  --arg hash "$hash" \
  --arg wineRev "$wine_rev" \
  --arg wineHash "$wine_hash" \
  '{
      kombucha: {
        version: $version,
        hash: $hash
      },
      wine: {
        rev: $wineRev,
        hash: $wineHash
      }
    }' >"$tmp"

chmod 644 "$tmp"
mv "$tmp" sources.json
