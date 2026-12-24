#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq common-updater-scripts

set -euo pipefail

feed() {
  curl -fsSL "https://api2.cursor.sh/updates/api/download/stable/${1}/sand"
}

linux_meta="$(feed linux-x64)"
version="$(jq -r '.version' <<<"$linux_meta")"
commit_sha="$(jq -r '.commitSha' <<<"$linux_meta")"

current_version="$(nix-instantiate --eval --raw -A grok-bot.version)"
current_commit="$(nix-instantiate --eval --raw -A grok-bot.commitSha)"

if [[ "$current_version" == "$version" && "$current_commit" == "$commit_sha" ]]; then
  echo "package is up-to-date: ${version} (${commit_sha})"
  exit 0
fi

if [[ "$current_commit" != "$commit_sha" ]]; then
  nix_file="$(nix-instantiate --eval --raw -A grok-bot.meta.position | sed -E 's/:[0-9]+$//')"
  grep -q -F "$current_commit" "$nix_file"
  sed -i "s|${current_commit}|${commit_sha}|" "$nix_file"
fi

systems=(
  "x86_64-linux|linux-x64|debUrl|https://downloads.cursor.com/grokbot/stable/${commit_sha}/linux/x64/grok-bot_${version}_amd64.deb"
  "aarch64-linux|linux-arm64|debUrl|https://downloads.cursor.com/grokbot/stable/${commit_sha}/linux/arm64/grok-bot_${version}_arm64.deb"
  "aarch64-darwin|darwin-arm64|downloadUrl|https://downloads.cursor.com/grokbot/stable/darwin-arm64/${version}/Grok_Bot_${version}.dmg"
)

for entry in "${systems[@]}"; do
  IFS='|' read -r system platform field url <<<"$entry"
  meta="$(feed "$platform")"
  got_version="$(jq -r '.version' <<<"$meta")"
  got_commit="$(jq -r '.commitSha' <<<"$meta")"
  got_url="$(jq -r ".${field}" <<<"$meta")"

  if [[ "$got_version" != "$version" || "$got_commit" != "$commit_sha" ]]; then
    echo "release feed mismatch for ${system}: ${got_version} ${got_commit}" >&2
    exit 1
  fi
  if [[ "$got_url" != "$url" ]]; then
    echo "unexpected ${system} url: ${got_url}" >&2
    echo "expected: ${url}" >&2
    exit 1
  fi

  hash="$(
    nix --extra-experimental-features nix-command hash convert --hash-algo sha256 "$(
      nix-prefetch-url "$url"
    )"
  )"

  update-source-version grok-bot "$version" "$hash" --system="$system" --ignore-same-version
done
