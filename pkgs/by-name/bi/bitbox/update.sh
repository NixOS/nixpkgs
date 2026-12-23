#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. -i bash -p bash cacert curl gawk gnugrep nix nix-update

set -euo pipefail

# Update BitBox itself, together with the npmDepsHash of the web frontend.
nix-update bitbox --subpackage web

version=$(nix-instantiate --eval --raw -A bitbox.version)

# breez-sdk-spark must match the Go bindings version pinned in BitBox's go.mod.
breezVersion=$(
  curl -fsSL "https://raw.githubusercontent.com/BitBoxSwiss/bitbox-wallet-app/v${version}/go.mod" |
    awk '$1 == "github.com/breez/breez-sdk-spark-go" { sub(/^v/, "", $2); print $2 }'
)

if [[ -z "$breezVersion" ]]; then
  echo "could not find breez-sdk-spark-go in go.mod of bitbox v${version}" >&2
  exit 1
fi

currentBreezVersion=$(nix-instantiate --eval --raw -A bitbox.breez-sdk-spark.version)

if [[ "$breezVersion" != "$currentBreezVersion" ]]; then
  nix-update bitbox.breez-sdk-spark --version "$breezVersion"
fi
