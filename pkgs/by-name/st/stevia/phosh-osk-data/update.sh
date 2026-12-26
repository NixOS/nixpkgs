#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl git jq coreutils
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

base_url="https://data.phosh.mobi/osk-data/"
sources="pkgs/by-name/st/stevia/phosh-osk-data/sources.json"

# Taken from pkgs/build-support/fetchurl/builder.sh
curlVersion=$(curl -V | head -1 | cut -d' ' -f2)
curl=(
    curl
    --location
    --max-redirs 20
    --retry 3
    --retry-all-errors
    --user-agent "curl/$curlVersion nixpkgs updater"
)

versions=()
while read -r line; do
  if [[ "$line" == *'<a href="'*.*.*'/">'* ]]; then
    line="${line#*<a href=\"}"
    line="${line%%\">*}"
    line="${line%%/}"
    versions+=("$line")
  fi
done < <("${curl[@]}" -sS "$base_url")

if [[ "${#versions[@]}" -gt 0 ]]; then
  latest_tag=$(printf "%s\n" "${versions[@]}" | sort -V | tail -n1)
  current_ver=$({ read -r -d "" || printf '%s' "$REPLY"; } < "$sources" | jq -r '.version')

  if [[ "$current_ver" == "$latest_tag" ]]; then
    echo "No new versions found (Latest: $latest_tag)" >&2
    exit
  fi

  json='{"version":"'"$latest_tag"'"}'
else
  echo "Could not find any versions at $base_url" >&2
  exit 1
fi

while read -r line; do
  if [[ "$line" == *'<a href="database_'*'.db">'* ]]; then
    # Get all available languages from href attributes
    line="${line#*<a href=\"}"
    line="${line%%\">*}"
    line="${line#*database_}"
    line="${line%%.db}"

    echo "Fetching '$line'"

    # Convert sha256sum into SRI
    hash=$("${curl[@]}" --progress-bar "$base_url$latest_tag/presage/database_$line.db" | sha256sum)
    hash="${hash:0:64}"
    hash=$(nix-hash --type sha256 --to-sri "$hash")

    # Add hash to JSON
    json=$(echo "$json" | jq -rc '.languages += {"'"$line"'": "'"$hash"'"}')
  fi
done < <("${curl[@]}" -sS "$base_url$latest_tag/presage")

echo "$json" | jq > "$sources"
