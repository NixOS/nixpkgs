#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix common-updater-scripts

set -euo pipefail

latestTag=$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
  https://api.github.com/repos/anomalyco/blood/releases/latest | jq -r .tag_name)
latestVersion=${latestTag#v}
currentVersion=$(nix-instantiate --eval --raw -A blood.version)

echo "latest  version: $latestVersion"
echo "current version: $currentVersion"

if [[ "$latestVersion" == "$currentVersion" ]]; then
  echo "package is up-to-date"
  exit 0
fi

# The source tarball.
update-source-version blood "$latestVersion"

# The seed compilers. Upstream publishes SHA256SUMS.txt, so the large
# archives need no download.
sums=$(curl -fsSL "https://github.com/anomalyco/blood/releases/download/$latestTag/SHA256SUMS.txt")

declare -A hosts=(
  [x86_64-linux]=linux-x86_64
  [aarch64-linux]=linux-arm64
  [aarch64-darwin]=macos-arm64
)

for system in "${!hosts[@]}"; do
  archive="blood-$latestVersion-${hosts[$system]}.tar.gz"
  hex=$(awk -v name="$archive" '$2 == name || $2 == "*" name { print $1 }' <<<"$sums")
  if [[ ! "$hex" =~ ^[0-9a-fA-F]{64}$ ]]; then
    echo "no checksum for $archive in SHA256SUMS.txt" >&2
    exit 1
  fi
  hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$hex")
  update-source-version blood "$latestVersion" "$hash" --system="$system" --source-key=seed --ignore-same-version
done
