#!/usr/bin/env nix-shell
#!nix-shell -i bash --packages common-updater-scripts curl jq
# shellcheck shell=bash

set -euo pipefail

package_dir=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

github() {
  curl ${GITHUB_TOKEN:+--user ":$GITHUB_TOKEN"} --silent --show-error --fail --location \
    "https://api.github.com/repos/openai/codex/$1"
}

update_codex() {
  local commit
  commit=$(github "commits/$tag" | jq --exit-status --raw-output '.sha')
  update-source-version codex "$version" --rev="$commit"
  update-source-version codex --source-key=cargoDeps.vendorStaging --ignore-same-version
}

write_v8_fetcher() {
  local file=$1 fetcher=$2 prefix=$3 suffix=$4 hash filename target
  {
    cat <<EOF
# auto-generated file -- DO NOT EDIT!
{ $fetcher }:

$fetcher {
  version = "$v8_version";
  shas = {
EOF
    while read -r hash filename; do
      case "$filename" in
        "$prefix"*"$suffix")
          target=${filename#"$prefix"}
          target=${target%"$suffix"}
          case "$target" in
            *-unknown-linux-*|*-apple-darwin)
              printf '    %s = "%s";\n' "$target" "$hash"
              ;;
          esac
          ;;
      esac
    done < "$checksums"
    printf '  };\n}\n'
  } > "$package_dir/$file.tmp"
  mv "$package_dir/$file.tmp" "$package_dir/$file"
}

update_v8() {
  local src v8_version checksums
  src=$(nix-build --no-out-link --attr codex.src)
  v8_version=$(nix eval --impure --raw --expr "
    let lock = builtins.fromTOML (builtins.readFile $src/codex-rs/Cargo.lock);
    in (builtins.head (builtins.filter (p: p.name == \"v8\") lock.package)).version
  ")
  checksums="$src/third_party/v8/rusty_v8_${v8_version//./_}.sha256"

  write_v8_fetcher librusty_v8.nix fetchLibrustyV8 librusty_v8_ptrcomp_sandbox_release_ .a.gz
  write_v8_fetcher librusty_v8_src_binding.nix fetchLibrustyV8SrcBinding src_binding_ptrcomp_sandbox_release_ .rs
}

tag=$(github releases/latest | jq --exit-status --raw-output '.tag_name | select(test("^rust-v[0-9]+[.][0-9]+[.][0-9]+$"))')
version=${tag#rust-v}
current_version=$(nix eval --file . --raw codex.version)
if [[ $version == "$current_version" ]]; then
  exit 0
fi

update_codex
update_v8
