#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix nix-update
# shellcheck shell=bash

# Updates the plugin, then re-pins the model files that upstream's
# ci/download-dlib-models.sh fetches, rewriting them in models.nix.

set -euo pipefail

attr="${UPDATE_NIX_ATTR_PATH:-obs-studio-plugins.obs-face-tracker}"
dir="$(dirname "$(readlink -f "$0")")"
models="$dir/models.nix"

prefetch() {
  nix-hash --type sha256 --to-sri "$(nix-prefetch-url --type sha256 "$@" 2>/dev/null)"
}

nix-update "$attr"

version="$(nix-instantiate --eval --raw -A "$attr.version")"

script="$(curl -fsSL "https://raw.githubusercontent.com/norihiro/obs-face-tracker/$version/ci/download-dlib-models.sh")"

# The HOG model is a release asset; upstream's script names the release it comes from
hogUrl="$(grep -oE 'https://github.com/norihiro/obs-face-tracker/releases/download/[^ ]+/frontal_face_detector\.dat\.bz2' <<<"$script")"

# URL and hash of every file in models.nix, one per line
sources() {
  nix-instantiate --eval --strict --json -E "
    let d = (import ./. { }).$attr.dlibModels; in
    map (s: { url = builtins.head s.urls; hash = s.outputHash; })
      (builtins.attrValues d.models ++ [ d.license d.readme ])
  " | jq -r '.[] | "\(.url) \(.hash)"'
}

# Fail if upstream starts using a dlib-models file that models.nix doesn't fetch yet
known="$(sources | awk '{ print $1 }' | xargs -n1 basename)"
grep -oE 'dlib-models/[A-Za-z0-9_.-]+' <<<"$script" | sed 's|^dlib-models/||' | sort -u | while read -r f; do
  if ! grep -qxF "$f" <<<"$known"; then
    echo "error: upstream now uses dlib-models/$f; add it to models.nix and package.nix" >&2
    exit 1
  fi
done

# Upstream clones dlib-models at HEAD, so track its latest commit
rev="$(curl -fsSL https://api.github.com/repos/davisking/dlib-models/commits/master | jq -r .sha)"
oldRev="$(grep -oP 'dlibModelsRev = "\K[0-9a-f]+' "$models")"
oldHogUrl="$(sources | awk '/frontal_face_detector/ { print $1 }')"
sed -i -e "s|$oldRev|$rev|" -e "s|$oldHogUrl|$hogUrl|" "$models"

# The URLs now point at the new files; replace each old hash with the new one
sources | while read -r url hash; do
  sed -i "s|\"$hash\"|\"$(prefetch "$url")\"|" "$models"
done
