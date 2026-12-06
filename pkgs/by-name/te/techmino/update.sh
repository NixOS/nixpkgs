#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cargo nix nix-update
# shellcheck shell=bash

set -euo pipefail

nix-update techmino

old_version="$(nix-instantiate --eval --raw -A techmino.ccloader.version)"
nix-update techmino.ccloader
if [[ "$old_version" == "$(nix-instantiate --eval --raw -A techmino.ccloader.version)" ]]; then
  exit 0
fi

# Upstream does not ship a Cargo.lock for libcoldclear, and its postPatch
# rewrites the manifests (it drops the workspace and uses a local pcf). So
# `nix-update --generate-lockfile`, which works on the unpatched source,
# cannot be used: generate the lockfile from the patched source instead.
# shellcheck disable=SC2016 # a Nix expression, not shell
src=$(nix-build --no-out-link -E '
  (import ./. { }).techmino.libcoldclear.overrideAttrs (old: {
    cargoDeps = null;
    cargoVendorDir = ".";
    postPatch = old.postPatch + "\ncd ..\ncp -r . $out\nexit 0\n";
    outputs = [ "out" ];
    separateDebugInfo = false;
  })
')

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

cp -r --no-preserve=mode "$src/." "$tmp"
rm -f "$tmp/c-api/Cargo.lock"
cargo generate-lockfile --manifest-path "$tmp/c-api/Cargo.toml"
cp "$tmp/c-api/Cargo.lock" pkgs/by-name/te/techmino/Cargo.lock
