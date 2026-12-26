#!/usr/bin/env nix-shell
#!nix-shell -I nixpkgs=./. --pure -i bash -p bash cacert curl jq xq-xml nix common-updater-scripts gnugrep
set -euo pipefail

nix() { command nix --extra-experimental-features nix-command "$@"; }


new_version="$(curl -Ls https://www.escapemotions.com/products/rebelle/download.php | xq --no-pager -q 'h3 > div.support-nadpis.products' | head -n1 | grep -o '[0-9]\.[0-9]\.[0-9]')"
if [ -z "$new_version" ]; then
  echo "ERROR: failed to determine latest version"
  exit 1
fi
old_version="$(nix eval --raw -f . rebelle.version)"

if [[ "$new_version" == "$old_version" ]]; then
    echo "Already up to date."
    exit 0
fi

echo "Updating rebelle from $old_version to $new_version..."

for pair in \
    'x86_64-linux:_Linux.AppImage' \
    'aarch64-darwin:_MacOS_64bit.dmg'
do
    system="${pair%%:*}"
    asset="${pair#*:}"

    echo "Prefetching $asset..."
    hash="$(nix store prefetch-file --json --hash-type sha256 \
        "https://escapemotions1.b-cdn.net/products/rebelle/update/dl.php?filename=Rebelle_v${new_version}${asset}" | jq -r '.hash')"

    echo "$system ($asset): hash = $hash"
    update-source-version rebelle "$new_version" "$hash" --system="$system" --ignore-same-version
done
