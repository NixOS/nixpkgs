#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. -i bash -p nix-update yq-go
#shellcheck shell=bash

set -euo pipefail

export NIXPKGS_ALLOW_INSECURE=1 # package has knownVulnerabilities
attr="$UPDATE_NIX_ATTR_PATH"

nix-update "$attr"

# The worker-deploy build step embeds the darwin fs-safe native addons; package.nix
# pre-seeds them so the build stays offline. Sync their pins with the new lockfile.
src=$(nix-build --no-out-link -A "$attr.src")
lock="$src/pnpm-lock.yaml"
pkgFile=$(nix-instantiate --eval --raw -A "$attr.meta.position" | sed 's/:[0-9]*$//')

# pnpm-lock.yaml holds an environment document followed by the dependency document.
deps='select(document_index == 1)'

fsSafe=$(yq -r "$deps | .importers[\".\"].dependencies[\"@openclaw/fs-safe\"].version" "$lock")
fsSafe=${fsSafe%%(*}

nativeVersion=
for target in darwin-arm64 darwin-x64; do
  name="@openclaw/fs-safe-$target"
  version=$(yq -r "$deps | .snapshots[\"@openclaw/fs-safe@$fsSafe\"].optionalDependencies[\"$name\"]" "$lock")
  integrity=$(yq -r "$deps | .packages[\"$name@$version\"].resolution.integrity" "$lock")
  if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || $integrity != sha512-* ]]; then
    echo "could not resolve $name for @openclaw/fs-safe@$fsSafe (got '$version' '$integrity')" >&2
    exit 1
  fi
  if [[ -n $nativeVersion && $nativeVersion != "$version" ]]; then
    echo "darwin fs-safe addons disagree on version ($nativeVersion vs $version)" >&2
    exit 1
  fi
  nativeVersion=$version
  # -z: nixfmt may wrap the long hash onto the line after `=`.
  sed -z -i "s|\"$target\" =\([[:space:]]*\)\"sha512-[^\"]*\";|\"$target\" =\1\"$integrity\";|" "$pkgFile"
done

sed -i "s|fsSafeNativeVersion = \"[^\"]*\";|fsSafeNativeVersion = \"$nativeVersion\";|" "$pkgFile"
