#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix nurl yq

set -euo pipefail
sources=pkgs/by-name/po/pob-redux/sources.json

repo=$(jq -r '.src | .owner + "/" + .repo' "$sources")
tag=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | jq -er .tag_name)
if [[ $tag == "$(jq -r .src.tag "$sources")" ]]; then
  exit 0
fi

release=$(nix --extra-experimental-features nix-command store prefetch-file \
  --unpack --name source --json "https://github.com/$repo/archive/$tag.tar.gz")
src=$(jq -er .storePath <<< "$release")
hash=$(jq -er .hash <<< "$release")
manifest=$(jq --arg tag "$tag" --arg hash "$hash" '.src += {$tag, $hash}' "$sources")

for game in poe1 poe2; do
  rev=$(tomlq -er ".$game.commit" "$src/pob-sync.toml")
  if [[ $rev == "$(jq -r ".$game.rev" "$sources")" ]]; then
    continue
  fi

  repo=$(jq -r --arg game "$game" '.[$game] | .owner + "/" + .repo' "$sources")
  hash=$(nix --extra-experimental-features nix-command store prefetch-file \
    --unpack --name source --json "https://github.com/$repo/archive/$rev.tar.gz" | jq -er .hash)
  manifest=$(jq --arg game "$game" --arg rev "$rev" --arg hash "$hash" \
    '.[$game] += {$rev, $hash}' <<< "$manifest")
done

modules=$(jq -r '.modules[]' "$src/project.inlang/settings.json" | while IFS= read -r url; do
  hash=$(nix --extra-experimental-features nix-command store prefetch-file --json "$url" | jq -er .hash) || exit 1
  jq -n --arg url "$url" --arg hash "$hash" '{$url, $hash}' || exit 1
done | jq -s '.')
manifest=$(jq --argjson modules "$modules" '.inlangModules = $modules' <<< "$manifest")

hash=$(nurl --expr "with import ./. {}; (rustPlatform.fetchCargoVendor {
  src = $src;
  hash = lib.fakeHash;
}).vendorStaging")
manifest=$(jq --arg hash "$hash" '.cargoHash = $hash' <<< "$manifest")

for system in x86_64-linux aarch64-linux; do
  hash=$(nurl --expr "((import ./. { system = \"$system\"; }).pob-redux.nodeModules.overrideAttrs {
    src = $src;
  })")
  manifest=$(jq --arg system "$system" --arg hash "$hash" \
    '.nodeModules[$system] = $hash' <<< "$manifest")
done

tmp=$(mktemp "$sources.XXXXXX")
trap 'rm -f "$tmp"' EXIT

printf '%s\n' "$manifest" > "$tmp"
chmod --reference="$sources" "$tmp"
mv "$tmp" "$sources"
echo "updated $sources to $tag"
