#!/usr/bin/env nix-shell
#!nix-shell -i bash -p coreutils jq nix nix-update

set -euo pipefail

package=bitfocus-companion
package_dir=$(dirname "$(realpath "$0")")

nix-update "$package" "$@"
src=$(nix-build --no-out-link --attr "$package.src")

jq . "$src/assets/builtin-surface-modules.json" > "$package_dir/builtin-surface-modules.json"
