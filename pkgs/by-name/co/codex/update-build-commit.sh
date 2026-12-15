#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq gnused common-updater-scripts
# shellcheck shell=bash

set -eu -o pipefail

package_dir=$(dirname "$(readlink --canonicalize-existing "${BASH_SOURCE[0]}")")
package_file="$package_dir/package.nix"
release=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location \
  "https://api.github.com/repos/openai/codex/releases/latest")
tag=$(jq --exit-status --raw-output '.tag_name' <<<"$release")
if [[ ! "$tag" =~ ^rust-v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Unexpected Codex release tag: $tag" >&2
  exit 1
fi
commit=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location \
  "https://api.github.com/repos/openai/codex/commits/$tag" \
  | jq --exit-status --raw-output '.sha')

sed --in-place --regexp-extended \
  "s|buildCommit = \"[0-9a-f]{40}\";|buildCommit = \"$commit\";|" \
  "$package_file"

(cd "$package_dir/../../../.." && update-source-version "${UPDATE_NIX_ATTR_PATH:-codex}" "${tag#rust-v}" \
  --file="$package_file")
