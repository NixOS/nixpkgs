#!/usr/bin/env nix-shell
#!nix-shell -i bash -p nix nix-update
# shellcheck shell=bash

set -euo pipefail

old_version="$(nix-instantiate --eval --raw -A aflplusplus.version)"
nix-update aflplusplus
if [[ "$old_version" == "$(nix-instantiate --eval --raw -A aflplusplus.version)" ]]; then
  exit 0
fi

# With Nyx support the source includes submodules, so it has its own hash.
# libnyx is built from one of them, and has no Cargo.lock upstream.
nyx="$(mktemp --suffix=.nix)"
trap 'rm -f -- "$nyx"' EXIT
cat >"$nyx" <<NIX
{ ... }:
{
  aflplusplus = (import $PWD { }).aflplusplus.override { withNyx = true; };
}
NIX

nix-update --file "$nyx" --version=skip aflplusplus
nix-update --file "$nyx" --version=skip --generate-lockfile \
  --lockfile-metadata-path nyx_mode/libnyx/libnyx aflplusplus.libnyx
