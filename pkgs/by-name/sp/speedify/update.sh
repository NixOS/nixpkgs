#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gawk coreutils common-updater-scripts
#shellcheck shell=bash
set -euo pipefail

index="https://apt.connectify.me/dists/speedify/main/binary-amd64/Packages"

# Emit "<version> <sha256>" for every speedify entry, then keep the newest.
read -r version sha256 < <(
  curl --silent --show-error --fail --proto '=https' "$index" |
    awk '
      /^Package: /  { pkg = $2; ver = ""; sha = "" }
      /^Version: /  { ver = $2 }
      /^SHA256: /   { sha = $2 }
      /^$/          { if (pkg == "speedify" && ver && sha) print ver, sha; pkg = "" }
      END           { if (pkg == "speedify" && ver && sha) print ver, sha }
    ' |
    sort -V -k1,1 |
    tail -n1
)

if [[ -z ${version:-} ]]; then
  echo "could not find a speedify version in $index" >&2
  exit 1
fi

hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$sha256")
update-source-version speedify "$version" "$hash"
