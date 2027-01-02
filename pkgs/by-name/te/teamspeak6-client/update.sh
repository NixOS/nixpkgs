#!/usr/bin/env nix-shell
#!nix-shell --pure -i bash -p bash curl cacert common-updater-scripts gnugrep nix nix-update jq
set -euo pipefail

download_url=$(
    curl --fail --silent --show-error "https://teamspeak.com/en/downloads/#ts6client" |
        grep -o 'https://files.teamspeak-services.com/pre_releases/client/.*/teamspeak-client.tar.xz' |
        head -n1
)

latest_version=$(
    sed -n 's|.*/client/\(.*\)/teamspeak-client.tar.xz|\1|p' <<< "$download_url"
)

current_version=$(nix eval --raw .#teamspeak6-client.version)

echo "latest  version: $latest_version"
echo "current version: $current_version"

if [[ "$latest_version" == "$current_version" ]]; then
    echo "package is up-to-date"
    exit 0
fi

get_latest_snapshot_url() {
    local resp
    resp=$(curl -L --fail --silent --show-error \
        "https://archive.org/wayback/available?url=$1")

    if ! jq -e '.archived_snapshots | has("closest")' <<< "$resp" > /dev/null ||
       ! jq -e '.archived_snapshots.closest.available' <<< "$resp" > /dev/null; then
        return 1
    fi

    snapshot_url=$(
        jq -r '.archived_snapshots.closest.url' <<< "$resp" | sed 's|^http:|https:|'
    )
}

upload_archive() {
    echo "trying to upload $1 to the Internet Archive"

    snapshot_url="$(curl -L --fail --silent --show-error --retry 5 \
        --retry-delay 30 --retry-all-errors --retry-max-time 600 \
        --max-time 600 -o /dev/null --write-out '%{url_effective}' \
        "https://web.archive.org/save/$1")"

    if [[ ! "$snapshot_url" =~ ^https://web.archive.org/web/.*$ ]]; then
        echo "failed to upload $1 to the Internet Archive"
        exit 1
    fi

    echo "successfully uploaded $1 to the Internet Archive"

    local tries=20
    for i in $(seq $tries); do
        echo "waiting for the snapshot to become available for download ($i/$tries)"
        if curl --head --fail --max-redirs 0 --silent -o /dev/null "$snapshot_url"; then
            return 0
        fi
        sleep 30
    done

    echo "failed to fetch uploaded tarball back from the Internet Archive"
    exit 1
}

if ! get_latest_snapshot_url "$download_url"; then
    upload_archive "$download_url"
fi

hash=$(nix store prefetch-file --json --hash-type sha256 "$snapshot_url" | jq -r .hash)

update-source-version teamspeak6-client "$latest_version" "$hash" "$snapshot_url"

echo "updated to $latest_version"
