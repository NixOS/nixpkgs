#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl gnugrep gnused coreutils
# shellcheck shell=bash

set -eu -o pipefail

echo "librusty_v8: UPDATING"

PACKAGE_DIR=$(dirname "$(readlink --canonicalize-existing "${BASH_SOURCE[0]}")")
CODEX_VERSION=$(sed -nE 's/^  version = "([^"]+)";/\1/p' "$PACKAGE_DIR/package.nix")
SOURCE_URL="https://raw.githubusercontent.com/openai/codex/rust-v$CODEX_VERSION"
CARGO_LOCK=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location "$SOURCE_URL/codex-rs/Cargo.lock")
NEW_VERSION=$(echo "$CARGO_LOCK" | grep --after-context 5 'name = "v8"' | grep 'version =' | sed -E 's/version = "//;s/"//')

# Codex publishes its own sandbox-enabled V8 archives and bindings. Refresh
# their hashes even when the V8 crate version has not changed.
CHECKSUMS=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location \
  "$SOURCE_URL/third_party/v8/rusty_v8_${NEW_VERSION//./_}.sha256")

write_hashes() {
  local prefix="$1" suffix="$2" hash filename target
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
  done <<< "$CHECKSUMS"
}

OUTPUT_FILE="$PACKAGE_DIR/librusty_v8.nix"
TEMP_FILE="$OUTPUT_FILE.tmp"
cat >"$TEMP_FILE" <<EOF
# auto-generated file -- DO NOT EDIT!
{ fetchLibrustyV8 }:

fetchLibrustyV8 {
  version = "$NEW_VERSION";
  shas = {
$(write_hashes librusty_v8_ptrcomp_sandbox_release_ .a.gz)
  };
}
EOF

mv "$TEMP_FILE" "$OUTPUT_FILE"

OUTPUT_FILE="$PACKAGE_DIR/librusty_v8_src_binding.nix"
TEMP_FILE="$OUTPUT_FILE.tmp"
cat >"$TEMP_FILE" <<EOF
# auto-generated file -- DO NOT EDIT!
{ fetchLibrustyV8SrcBinding }:

fetchLibrustyV8SrcBinding {
  version = "$NEW_VERSION";
  shas = {
$(write_hashes src_binding_ptrcomp_sandbox_release_ .rs)
  };
}
EOF

mv "$TEMP_FILE" "$OUTPUT_FILE"

echo "librusty_v8: UPDATE DONE"
