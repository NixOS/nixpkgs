#!/usr/bin/env bash
set -euo pipefail

attr="$UPDATE_NIX_ATTR_PATH"

curl_args=(-fsSL)
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  curl_args+=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

commit="$(
  curl "${curl_args[@]}" \
    "https://api.github.com/repos/9001/copyparty/commits?sha=hovudstraum&path=bin/u2c.py&per_page=1" |
    jq -r '.[0] | .sha + " " + .commit.committer.date[:10]'
)"
read -r rev date <<<"$commit"

old_rev="$(nix-instantiate --eval -A "$attr.src.rev" | tr -d '"')"
if [[ "$rev" == "$old_rev" ]]; then
  echo "u2c.py unchanged since $rev" >&2
  echo "[]"
  exit 0
fi

s_version="$(
  curl "${curl_args[@]}" "https://raw.githubusercontent.com/9001/copyparty/$rev/bin/u2c.py" |
    sed -nE 's/^S_VERSION = "([^"]+)"$/\1/p' |
    head -n1
)"

if [[ -z "$s_version" ]]; then
  echo "Could not extract S_VERSION from u2c.py at $rev" >&2
  exit 1
fi

update-source-version "$attr" "$s_version-unstable-$date" \
  --rev="$rev" \
  --ignore-same-version \
  --print-changes
