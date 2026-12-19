#!/usr/bin/env nix-shell
#!nix-shell -i bash -p common-updater-scripts git nix-update
set -euo pipefail
latest_tag=$(list-git-tags --url="https://gitlab.gnome.org/World/Phosh/phosh-session-services.git" | sort -V | tail -n1)
latest_tag=${latest_tag##v}
cd "$(git rev-parse --show-toplevel)"
nix-update --version "$latest_tag" phosh-session-services
