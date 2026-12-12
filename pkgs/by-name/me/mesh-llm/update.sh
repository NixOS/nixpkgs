#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gitMinimal jq nix-update
# shellcheck shell=bash

# Updates mesh-llm and skippy-native-runtime together: the runtime is built
# from the Skippy release that the mesh-llm release pins.

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

version="$(curl -sSfL ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} \
  https://api.github.com/repos/Mesh-LLM/mesh-llm/releases/latest | jq -er '.tag_name | ltrimstr("v")')"

# scripts/skippy-pin.sh prints the Skippy repository, commit and version.
skippy_version="$(curl -sSfL "https://raw.githubusercontent.com/Mesh-LLM/mesh-llm/v$version/scripts/skippy-pin.sh" |
  sed -n 's/^pin_version="\([0-9][0-9.]*\)"$/\1/p')"
if [[ -z "$skippy_version" ]]; then
  echo "mesh-llm $version pins no Skippy release in scripts/skippy-pin.sh" >&2
  exit 1
fi

# The runtime's own script, found through its package file.
runtime="$(nix-instantiate --eval -E 'with import ./. { }; skippy-native-runtime.meta.position' | tr -d '"' | cut -d: -f1)"
"$(dirname "$runtime")/update-release.sh" "$skippy_version"

nix-update mesh-llm --version "$version"
