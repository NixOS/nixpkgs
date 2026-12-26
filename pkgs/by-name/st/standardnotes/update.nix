{
  writeScript,
  lib,
  curl,
  runtimeShell,
  jq,
  coreutils,
  moreutils,
  nix,
  gnused,
}:

writeScript "update-standardnotes" ''
  #!${runtimeShell}
  PATH=${
    lib.makeBinPath [
      jq
      curl
      nix
      coreutils
      moreutils
      gnused
    ]
  }

  set -euo pipefail
  set -x

  tmpDir=$(mktemp -d)
  srcJson=pkgs/by-name/st/standardnotes/src.json
  jsonPath="$tmpDir"/latest

  oldVersion=$(jq -r .version < "$srcJson")

  set +x
  auth=()
  if [[ -n "''${GITHUB_TOKEN:-}" ]]; then
    auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
  fi
  curl --fail --silent --show-error "''${auth[@]}" \
    "https://api.github.com/repos/standardnotes/app/releases?per_page=100" \
    | jq --arg prefix "@standardnotes/desktop@" '
        [
          .[]
          | select(.draft == false)
          | select(.tag_name | startswith($prefix))
          | select([ .assets[].name ] | any(endswith("-linux-amd64.deb")))
        ]
        | sort_by(.tag_name | ltrimstr($prefix) | split(".") | map(tonumber? // 0))
        | last // {}
      ' > "$jsonPath"
  set -x

  tagName=$(jq -r .tag_name < "$jsonPath")

  if [[ ! "$tagName" =~ "desktop" ]]; then
    echo "no desktop release found in the release list (got tag '$tagName')"
    exit 1
  fi

  newVersion=$(jq -r .tag_name < "$jsonPath" | sed s,@standardnotes/desktop@,,g)

  if [[ "$oldVersion" == "$newVersion" ]]; then
    echo "version did not change"
    exit 0
  fi

  function getDownloadUrl() {
    jq -r ".assets[] | select(.name==\"standard-notes-$newVersion-$1.deb\") | .browser_download_url" < "$jsonPath"
  }

  function setJsonKey() {
    jq "$1 = \"$2\"" "$srcJson" | sponge "$srcJson"
  }

  function updatePlatform() {
    nixPlatform="$1"
    upstreamPlatform="$2"
    url=$(getDownloadUrl "$upstreamPlatform")
    hash=$(nix-prefetch-url "$url" --type sha512)
    sriHash=$(nix --extra-experimental-features nix-command hash to-sri --type sha512 $hash)
    setJsonKey .deb[\""$nixPlatform"\"].url "$url"
    setJsonKey .deb[\""$nixPlatform"\"].hash "$sriHash"
  }

  updatePlatform x86_64-linux linux-amd64
  updatePlatform aarch64-linux linux-arm64
  setJsonKey .version "$newVersion"
''
