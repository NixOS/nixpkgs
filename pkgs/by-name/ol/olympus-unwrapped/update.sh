#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq common-updater-scripts

set -eu -o pipefail

attr=olympus-unwrapped
nix_file=$(nix-instantiate --eval --strict -A "$attr.meta.position" | sed -re 's/^"(.*):[0-9]+"$/\1/')

api() {
  curl -sf "https://dev.azure.com/EverestAPI/Olympus/_apis/$1?api-version=7.1${2:-}"
}

pipeline_id=$(api pipelines | jq -er '
  .value
  | map(select(.name == "EverestAPI.Olympus"))
  | .[0].id
')

# Only consider builds of the main branch. The pipeline also builds pull requests.
build=$(api build/builds "&definitions=$pipeline_id&branchName=refs/heads/main&resultFilter=succeeded&queryOrder=finishTimeDescending&\$top=1" | jq -e '.value[0]')

build_id=$(echo "$build" | jq -er '.id')
commit=$(echo "$build" | jq -er '.sourceVersion')
version=$(echo "$build" | jq -er '.buildNumber')

sed -i 's|buildId\s*=\s*".*";|buildId = "'$build_id'";|' $nix_file
update-source-version $attr $version --rev=$commit

"$(nix-build --attr $attr.fetch-deps --no-out-link)"
