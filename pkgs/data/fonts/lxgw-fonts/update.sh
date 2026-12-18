#!/usr/bin/env nix-shell
#!nix-shell -i bash --keep GITHUB_TOKEN -p curl jq nix

set -euo pipefail

cd $(readlink -e $(dirname "${BASH_SOURCE[0]}"))

repos=(
  # OFL License
  "LxgwWenKai" "LxgwWenKaiGB" "LxgwWenKaiTC" "LxgwWenKaiKR" "LxgwWenKai-Lite"
  "LxgwWenKaiGB-Lite" "LxgwWenKai-Screen" "Pengli" "LxgwZhenKai" "LxgwBright"
  "LxgwBright-Code" "LxgwMarkerGothicKR" "LxgwSeal" "kose-font" "yozai-font"
  "975Yuan" "975Hei"
  # IPA License
  "LxgwNeoZhiSong" "LxgwNeoXiHei" "LxgwNeoXiZhi-Screen" "LxgwXiHei" "LxgwZhiSong"
  "NeoXiHei-Code"
)

{
  for repo in "${repos[@]}"; do
    latest_release_info=$(curl -s ${GITHUB_TOKEN:+ -H "Authorization: Bearer $GITHUB_TOKEN"} https://api.github.com/repos/lxgw/$repo/releases/latest)

    jq --arg repo "$repo" '
      {
        ($repo): {
          version: .tag_name,
          sources: (
            .assets
            | map(
                select(.name | endswith(".ttf") or endswith(".7z") or endswith(".tar.gz"))
                | {
                    key: (.name | if endswith(".tar.gz") then $repo else rtrimstr(".ttf") | rtrimstr(".7z") end),
                    value: { url: .browser_download_url, sha256: (.digest | ltrimstr("sha256:")) }
                  }
              )
            | from_entries
          )
        }
      }
    ' <<<"$latest_release_info"
  done

  # MarkerGothic has a duplicated ttf file in its repo/release assets,
  # so we need to fetch it manually instead of relying on its assets.
  marker_gothic_version=$(curl -s ${GITHUB_TOKEN:+ -H "Authorization: Bearer $GITHUB_TOKEN"} https://api.github.com/repos/lxgw/LxgwMarkerGothic/releases/latest | jq -r '.tag_name')
  marker_gothic_url="https://raw.githubusercontent.com/lxgw/LxgwMarkerGothic/refs/tags/${marker_gothic_version}/fonts/ttf/LXGWMarkerGothic-Regular.ttf"
  marker_gothic_hash=$(nix-prefetch-url --name "LXGWMarkerGothic-Regular-${marker_gothic_version}" "$marker_gothic_url")
  marker_gothic_hash=$(nix-hash --to-base16 --type sha256 "$marker_gothic_hash")

  cat <<EOF
{
  "LxgwMarkerGothic": {
    "version": "$marker_gothic_version",
    "sources": {
      "LXGWMarkerGothic-Regular": {
        "url": "$marker_gothic_url",
        "sha256": "$marker_gothic_hash"
      }
    }
  }
}
EOF
} | jq -s 'add' > "sources.json"
