#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix nix-update oras

set -euo pipefail

nix-update --use-github-releases dep-scan "$@"

token="$(curl -sSf "https://ghcr.io/token?service=ghcr.io&scope=repository:appthreat/vdb7-app-2y:pull" | jq -r .token)"
new_digest="$(
    curl -sSfI \
        -H "Authorization: Bearer $token" \
        -H "Accept: application/vnd.oci.manifest.v1+json, application/vnd.oci.image.manifest.v1+json" \
        "https://ghcr.io/v2/appthreat/vdb7-app-2y/manifests/v7.0.x-xz" \
        | tr -d '\r' \
        | awk -F': ' 'tolower($1)=="docker-content-digest"{print $2}'
)"
new_version="${new_digest#sha256:}"
old_version="$(nix eval --raw -f . "dep-scan.passthru.vdb.version")"

if [[ "$old_version" == "$new_version" ]]; then
    echo "dep-scan: VDB dataset is already up to date ($new_version)."
    exit 0
fi

echo "dep-scan: updating VDB dataset to $new_version..."
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
HOME="$tmpdir" oras pull --no-tty -o "$tmpdir/vdb" "ghcr.io/appthreat/vdb7-app-2y@sha256:$new_version"
chmod 0644 "$tmpdir/vdb"/*
new_hash="$(nix hash path "$tmpdir/vdb")"
old_hash="$(nix eval --raw -f . "dep-scan.passthru.vdb.outputHash")"

sed -i \
    -e "s|$old_version|$new_version|" \
    -e "s|$old_hash|$new_hash|" \
    pkgs/by-name/de/dep-scan/package.nix
