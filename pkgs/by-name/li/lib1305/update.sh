#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash curl cacert common-updater-scripts
#shellcheck shell=bash

set -eu -o pipefail

# upstream doesn't use git, but has this file specifically for versioning
version="$(curl https://lib1305.cr.yp.to/lib1305-latest-version.txt)"

update-source-version lib1305 "$version"
