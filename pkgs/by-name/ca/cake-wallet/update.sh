#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts coreutils curl gnused jq nix nix-prefetch-git python3 yq-go

set -euo pipefail

packageDir=$(dirname "$(realpath "$0")")
workDir=$(mktemp -d)
trap 'rm -rf "$workDir"' EXIT

version=$(curl -fsSL ${GITHUB_TOKEN:+--user ":$GITHUB_TOKEN"} \
  https://api.github.com/repos/cake-tech/cake_wallet/releases/latest |
  jq -er '.tag_name | ltrimstr("v")')
update-source-version cake-wallet "$version" --source-key=upstreamSrc
src=$(nix-build . -A cake-wallet.upstreamSrc --no-out-link)

updatePathDependency() {
  local attr=$1 rev
  rev=$(sed -nE 's/^HASH=([0-9a-f]{40})$/\1/p' "$src/scripts/prepare_$2.sh")
  test -n "$rev"
  if [[ $rev != "$(nix eval --raw --file . "cake-wallet.$attr.rev")" ]]; then
    update-source-version cake-wallet --source-key="$attr" --rev="$rev" --ignore-same-version
  fi
}

updatePathDependency torchDart torch
updatePathDependency reownFlutter reown

# Reuse hashes for unchanged Git revisions. The lockfile pins hundreds of repositories.
yq -o=json -P "$src/pubspec.lock" > "$workDir/lock.json"
jq --slurpfile old "$packageDir/pubspec.lock.json" --slurpfile hashes "$packageDir/git-hashes.json" '
  .packages |= with_entries(select(.value.source == "git" and
    (.value.description != $old[0].packages[.key].description or $hashes[0][.key] == null)))
' "$workDir/lock.json" > "$workDir/changed.json"

python3 "$(nix eval --raw --file . dart.fetchGitHashesScript)" \
  --input "$workDir/changed.json" --output "$workDir/hashes.json"

jq -S --slurpfile old "$packageDir/git-hashes.json" --slurpfile new "$workDir/hashes.json" '
  .packages | with_entries(select(.value.source == "git") | .value = ($new[0][.key] // $old[0][.key]))
' "$workDir/lock.json" > "$workDir/all-hashes.json"

mv "$workDir/all-hashes.json" "$packageDir/git-hashes.json"
mv "$workDir/lock.json" "$packageDir/pubspec.lock.json"
