#!/usr/bin/env nix-shell
#!nix-shell -i bash -p cacert curl gawk gitMinimal gnupg gnused ostree
#shellcheck shell=bash

set -euo pipefail

remote="https://app.linux-packages.notion.com"
appId="com.notion.app.desktop.notion"
attrPath="${UPDATE_NIX_ATTR_PATH:-notion-app}"
pkgDir="pkgs/by-name/no/notion-app/linux"
pkgFile="$pkgDir/package.nix"
gpgKey="$pkgDir/notion.pgp"

cd "$(git rev-parse --show-toplevel)"

x86Commit="$(curl -fsSL "$remote/refs/heads/app/$appId/x86_64/stable" | tr -d '[:space:]')"
armCommit="$(curl -fsSL "$remote/refs/heads/app/$appId/aarch64/stable" | tr -d '[:space:]')"

for commit in "$x86Commit" "$armCommit"; do
  if [[ ! "$commit" =~ ^[0-9a-f]{64}$ ]]; then
    echo "Unexpected OSTree commit hash: $commit" >&2
    exit 1
  fi
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/home"

HOME="$tmp/home" ostree init --repo="$tmp/repo" --mode=bare-user-only
ostree --repo="$tmp/repo" config set core.min-free-space-percent 0
HOME="$tmp/home" ostree --repo="$tmp/repo" remote add --gpg-import="$gpgKey" notion "$remote"
HOME="$tmp/home" ostree --repo="$tmp/repo" pull --commit-metadata-only notion "$x86Commit" "$armCommit" >/dev/null

commit_version() {
  local commit="$1"
  ostree --repo="$tmp/repo" show "$commit" |
    awk 'match($0, /Notion-(arm64-)?([0-9]+(\.[0-9]+)+)\.flatpak/, m) { print m[2]; exit }'
}

x86Version="$(commit_version "$x86Commit")"
armVersion="$(commit_version "$armCommit")"

if [[ -z "$x86Version" || -z "$armVersion" ]]; then
  echo "Failed to parse version from OSTree commit metadata (x86_64='$x86Version', aarch64='$armVersion')" >&2
  exit 1
fi

if [[ "$x86Version" != "$armVersion" ]]; then
  echo "Architecture version mismatch: x86_64 is $x86Version, aarch64 is $armVersion" >&2
  exit 1
fi

newVersion="$x86Version"

oldVersion="$(awk 'match($0, /^[[:space:]]*version = "([^"]+)";/, m) { print m[1]; exit }' "$pkgFile")"
oldX86Commit="$(sed -nE '/x86_64-linux = \{/,/\};/ s/^[[:space:]]*commit = "([^"]+)";/\1/p' "$pkgFile")"
oldArmCommit="$(sed -nE '/aarch64-linux = \{/,/\};/ s/^[[:space:]]*commit = "([^"]+)";/\1/p' "$pkgFile")"
oldX86Hash="$(sed -nE '/x86_64-linux = \{/,/\};/ s/^[[:space:]]*hash = "([^"]+)";/\1/p' "$pkgFile")"
oldArmHash="$(sed -nE '/aarch64-linux = \{/,/\};/ s/^[[:space:]]*hash = "([^"]+)";/\1/p' "$pkgFile")"

if [[ "$newVersion" == "$oldVersion" \
   && "$x86Commit" == "$oldX86Commit" \
   && "$armCommit" == "$oldArmCommit" \
   && -n "$oldX86Hash" \
   && -n "$oldArmHash" ]]; then
  echo "notion-app (linux) is already up to date ($oldVersion)."
  exit 0
fi

prefetch_hash() {
  local arch="$1"
  local commit="$2"
  local log hash

  echo "Prefetching $arch OSTree commit $commit..." >&2

  log="$(nix-build --no-out-link -E "
    let
      pkgs = import ./. { config.allowUnfree = true; };
    in
    pkgs.${attrPath}.src.overrideAttrs {
      name = \"notion-app-prefetch-${arch}\";
      commit = \"${commit}\";
      outputHash = pkgs.lib.fakeHash;
    }
  " 2>&1 || true)"

  hash="$(sed -nE 's/^[[:space:]]*got:[[:space:]]*(sha256-[A-Za-z0-9+/=]+)[[:space:]]*$/\1/p' <<< "$log" | tail -n1)"
  if [[ -z "$hash" ]]; then
    echo "Failed to extract NAR hash for $arch ($commit):" >&2
    printf '%s\n' "$log" >&2
    exit 1
  fi

  printf '%s\n' "$hash"
}

if [[ "$x86Commit" == "$oldX86Commit" && -n "$oldX86Hash" ]]; then
  x86Hash="$oldX86Hash"
else
  x86Hash="$(prefetch_hash x86_64 "$x86Commit")"
fi

if [[ "$armCommit" == "$oldArmCommit" && -n "$oldArmHash" ]]; then
  armHash="$oldArmHash"
else
  armHash="$(prefetch_hash aarch64 "$armCommit")"
fi

sed -i -E \
  -e "s|^([[:space:]]*version = \")[^\"]+(\";)|\1${newVersion}\2|" \
  -e "/x86_64-linux = \{/,/\};/ { s|^([[:space:]]*commit = \")[^\"]+(\";)|\1${x86Commit}\2|; s|^([[:space:]]*hash = )[^;]+(;)|\1\"${x86Hash}\"\2|; }" \
  -e "/aarch64-linux = \{/,/\};/ { s|^([[:space:]]*commit = \")[^\"]+(\";)|\1${armCommit}\2|; s|^([[:space:]]*hash = )[^;]+(;)|\1\"${armHash}\"\2|; }" \
  "$pkgFile"

echo "Updated notion-app (linux): ${oldVersion:-unknown} -> $newVersion"
