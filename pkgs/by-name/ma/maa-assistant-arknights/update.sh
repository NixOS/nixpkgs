#!/usr/bin/env -S nix shell nixpkgs#nix nixpkgs#curl nixpkgs#jq nixpkgs#nix-prefetch-github --command bash

set -euo pipefail

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
directory="$(dirname $0 | xargs realpath)"

version_stable="$(curl "https://api.github.com/repos/MaaAssistantArknights/MaaAssistantArknights/releases/latest" | jq -r '.tag_name')"

hash_stable=$(nix-prefetch-github MaaAssistantArknights MaaAssistantArknights --rev ${version_stable} -v | jq -r .hash)

version_beta="$(curl "https://api.github.com/repos/MaaAssistantArknights/MaaAssistantArknights/releases?per_page=1" | jq -r '.[0].tag_name')"

hash_beta=$(nix-prefetch-github MaaAssistantArknights MaaAssistantArknights --rev ${version_beta} -v | jq -r .hash)

cat > $directory/pin.json << EOF
{
  "stable": {
    "version": "${version_stable#*v}",
    "hash": "$hash_stable"
  },
  "beta": {
    "version": "${version_beta#*v}",
    "hash": "$hash_beta"
  }
}
EOF

cat $directory/pin.json
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
directory="$(dirname "$0" | xargs realpath)"
repo="MaaAssistantArknights/MaaAssistantArknights"

prefetch_source() {
    local version="$1" hash maa_utils_rev maa_utils_hash
    hash=$(nix-prefetch-github MaaAssistantArknights MaaAssistantArknights --rev "$version" -v | jq -er .hash) || return
    maa_utils_rev=$(curl -fsSL "https://api.github.com/repos/$repo/contents/src/MaaUtils?ref=$version" | jq -er .sha) || return
    maa_utils_hash=$(nix-prefetch-github MaaXYZ MaaUtils --rev "$maa_utils_rev" -v | jq -er .hash) || return

    jq -n --arg version "${version#v}" --arg hash "$hash" \
        --arg rev "$maa_utils_rev" --arg utilsHash "$maa_utils_hash" \
        '{version: $version, hash: $hash, maaUtils: {rev: $rev, hash: $utilsHash}}'
}

version=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | jq -er .tag_name)
pin=$(prefetch_source "$version")
printf '%s\n' "$pin" > "$directory/pin.json"
cat "$directory/pin.json"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
directory="$(dirname $0 | xargs realpath)"

version_stable="$(curl "https://api.github.com/repos/MaaAssistantArknights/MaaAssistantArknights/releases/latest" | jq -r '.tag_name')"

hash_stable=$(nix-prefetch-github MaaAssistantArknights MaaAssistantArknights --rev ${version_stable} -v | jq -r .hash)

version_beta="$(curl "https://api.github.com/repos/MaaAssistantArknights/MaaAssistantArknights/releases?per_page=1" | jq -r '.[0].tag_name')"

hash_beta=$(nix-prefetch-github MaaAssistantArknights MaaAssistantArknights --rev ${version_beta} -v | jq -r .hash)

cat > $directory/pin.json << EOF
{
  "stable": {
    "version": "${version_stable#*v}",
    "hash": "$hash_stable"
  },
  "beta": {
    "version": "${version_beta#*v}",
    "hash": "$hash_beta"
  }
}
EOF

cat $directory/pin.json
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
