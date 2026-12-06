{
  writeShellApplication,
  lib,
  curl,
  jq,
  coreutils,
  moreutils,
  nix,
}:

# `passthru.updateScript` has to be an executable file, while
# writeShellApplication builds a directory, hence lib.getExe.
lib.getExe (writeShellApplication {
  name = "update-standardnotes";

  runtimeInputs = [
    jq
    curl
    nix
    coreutils
    moreutils
  ];

  text = ''
    set -x

    tmpDir=$(mktemp -d)
    srcJson=pkgs/by-name/st/standardnotes/src.json
    jsonPath="$tmpDir"/latest

    oldVersion=$(jq -r .version < "$srcJson")

    # The upstream repo publishes one release per component (desktop, web,
    # mobile, ...), so the newest desktop release has to be picked from the
    # release list; the "latest" endpoint usually returns another component.
    # Unauthenticated GitHub API requests are limited to 60 per hour; export
    # GITHUB_TOKEN to raise that limit. xtrace is disabled here so the token
    # does not end up in the build log.
    set +x
    auth=()
    if [[ -n "''${GITHUB_TOKEN:-}" ]]; then
      auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
    fi
    curl --fail --silent --show-error "''${auth[@]}" \
      "https://api.github.com/repos/standardnotes/app/releases?per_page=100" > "$tmpDir"/releases || {
      echo "failed to fetch the release list from the GitHub API (see the curl error above; HTTP 403 means the API rate limit is exhausted)" >&2
      exit 1
    }
    set -x

    tagName=$(jq -r '
      [.[] | select(.tag_name | startswith("@standardnotes/desktop@"))][0].tag_name // empty
    ' < "$tmpDir"/releases)

    if [[ -z "$tagName" ]]; then
      echo "no desktop release found"
      exit 1
    fi

    jq --arg tag "$tagName" '.[] | select(.tag_name == $tag)' < "$tmpDir"/releases > "$jsonPath"

    newVersion=''${tagName#@standardnotes/desktop@}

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
      sriHash=$(nix --extra-experimental-features nix-command hash to-sri --type sha512 "$hash")
      setJsonKey .deb[\""$nixPlatform"\"].url "$url"
      setJsonKey .deb[\""$nixPlatform"\"].hash "$sriHash"
    }

    updatePlatform x86_64-linux linux-amd64
    updatePlatform aarch64-linux linux-arm64
    setJsonKey .version "$newVersion"
  '';
})
