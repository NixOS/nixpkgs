#!/usr/bin/env nix-shell
#!nix-shell -i bash -p nix-update nix gnused gawk

set -euo pipefail

attr=telepresence2
file=pkgs/by-name/te/telepresence2/package.nix

oldVersion=$(nix-instantiate --eval --raw -A "$attr.version")

nix-update "$attr" "$@"

newVersion=$(nix-instantiate --eval --raw -A "$attr.version")

# keep the upstream source references in the comments in sync
sed -i -e "s|/blob/v$oldVersion/|/blob/v$newVersion/|g" "$file"

# The helm chart schema is generated from the kubernetes JSON schema matching
# the k8s.io/client-go version in go.mod
# ref: https://github.com/telepresenceio/telepresence/blob/7a2b9f553fb51ef252df957916c7b831bd65c1ce/build-aux/main.mk#L545
src=$(nix-build --no-out-link -A "$attr.src")
k8sVersion=$(awk '$1 == "k8s.io/client-go" { print $2 }' "$src/go.mod" | sed -e 's/^v0\./v1./')

if [[ ! $k8sVersion =~ ^v1\.[0-9]+\.[0-9]+$ ]]; then
  echo "could not determine the k8s version from go.mod, got: '$k8sVersion'" >&2
  exit 1
fi

url="https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/$k8sVersion-standalone/_definitions.json"
k8sDefsHash=$(nix-hash --to-sri --type sha256 "$(nix-prefetch-url "$url")")

sed -i \
  -e "s|k8sVersion = \"[^\"]*\";|k8sVersion = \"$k8sVersion\";|" \
  -e "/k8sDefsJson = fetchurl {/,/};/ s|hash = \"[^\"]*\";|hash = \"$k8sDefsHash\";|" \
  "$file"
