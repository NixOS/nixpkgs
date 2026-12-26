#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq
# shellcheck shell=bash
set -euo pipefail

sources=$(dirname -- "$0")/sources.json
work=$(mktemp -d "${sources}.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

endpoint=https://updates.discord.com/distributions/phoenix/manifests/latest
declare -A pending targets
queue() {
  local system=$1 platform=$2 arch=$3 channel=$4
  local key="$channel-$system"
  pending[$key]="$endpoint?channel=$channel&platform=$platform&arch=$arch"
  targets[$key]="$platform/$arch"
}

for channel in canary development ptb stable; do
  queue aarch64-darwin osx arm64 "$channel"
  queue x86_64-linux linux x64 "$channel"
  queue aarch64-linux linux arm64 "$channel"
done

validate() {
  local key=$1 status=$2
  local channel=${key%%-*} system=${key#*-} manifest=$work/$key
  if [[ $status != 200 ]]; then
    # Discord returns this response for unpublished ARM64 Linux channels
    if [[ $system == aarch64-linux && $status == 500 &&
      $(< "$manifest") == "could not build manifest" ]] &&
      jq -e --arg channel "$channel" --arg system "$system" \
        '.[$channel][$system] == null' "$sources" > /dev/null; then
      return 0
    fi
    printf '%s: manifest request returned HTTP %s\n' "$key" "$status" >&2
    exit 1
  fi

  jq -es --arg system "$system" --arg target "${targets[$key]}" --arg channel "$channel" '
    if length != 1 then error("expected one manifest")
    elif .[0].required_modules == [] then .[0].full
    else error("standalone host cannot supply required_modules=\(.[0].required_modules)")
    end
    | if (.host_version | type == "array" and length >= 2 and
        all(.[]; type == "number" and . >= 0 and . == floor)) | not
      then error("invalid host version") end
    | (.host_version | join(".")) as $version
    | "/distro/phoenix/\($channel)/\($target)/\($version)/full.distro" as $path
    | "https://\($channel).dl2.discordapp.net\($path)" as $url
    # Discord alternates between two CDNs for the same package
    | if .url != $url and .url != "https://dl.discordapp.net\($path)"
      then error("unexpected download URL: \(.url)") end
    | if (.package_sha256 | type == "string" and test("\\A[0-9a-f]{64}\\z")) | not
      then error("invalid package hash") end
    | {($channel): {($system): {version: $version, url: $url, hash: ("sha256:" + .package_sha256)}}}' \
    "$manifest" > "$manifest.json"
}

# A successful HTTP transfer can still return an invalid manifest
for attempt in 1 2 3; do
  downloads=()
  for key in "${!pending[@]}"; do
    downloads+=(--output "$work/$key" "${pending[$key]}")
  done
  curl --disable --silent --show-error --parallel --parallel-max 4 --fail-early \
    --retry 2 --retry-max-time 60 --max-time 30 --write-out '%{http_code} %{filename_effective}\n' \
    "${downloads[@]}" > "$work/status"

  while read -r status manifest; do
    key=${manifest##*/}
    if validate "$key" "$status"; then
      unset 'pending[$key]'
    fi
  done < "$work/status"
  ((${#pending[@]})) || break
  if ((attempt == 3)); then
    echo "Invalid Phoenix manifests: ${!pending[*]}" >&2
    exit 1
  fi
  echo "Retrying Phoenix manifests: ${!pending[*]}" >&2
  sleep "$attempt"
done
jq -s 'reduce .[] as $entry ({}; . * $entry)' "$work"/*.json > "$work/sources.json"

changes=$(jq -n --slurpfile old "$sources" --slurpfile new "$work/sources.json" --arg file "$sources" '
  $old[0] as $before | $new[0] as $after
  | [
      ($before * $after) | to_entries[]
      | .key as $channel | .value | keys[] as $system
      | $before[$channel][$system] as $from
      | $after[$channel][$system] as $to
      | select($from != $to)
      | "\($channel) (\($system)): " +
        (if $from.version == $to.version then "\($to.version) (source changed)"
         else "\($from.version // "unavailable") -> \($to.version // "unavailable")"
         end)
    ] as $changes
  | if $changes == [] then []
    else [{
      attrPath: "discord-phoenix",
      files: [$file],
      commitMessage: "discord-phoenix: update channel sources",
      commitBody: ($changes | join("\n"))
    }]
    end')
if [[ $changes != '[]' ]]; then
  mv -- "$work/sources.json" "$sources"
fi
printf '%s\n' "$changes"
