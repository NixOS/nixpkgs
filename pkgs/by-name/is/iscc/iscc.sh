#!/usr/bin/env bash

set -euo pipefail

export PATH="@path@:$PATH"
export WINEDEBUG="${WINEDEBUG:--all}"
export WINEDLLOVERRIDES="${WINEDLLOVERRIDES:-mscoree=;winemenubuilder.exe=}"

if [[ -z "${WINEPREFIX:-}" ]]; then
  WINEPREFIX="$(mktemp -d)"
  export WINEPREFIX
  trap 'wineserver -k || true; rm -rf "$WINEPREFIX"' EXIT
fi

args=()
for arg in "$@"; do
  # ISCC parses a leading / as an option
  if [[ "$arg" == /* && -f "$arg" ]]; then
    arg="$(winepath -w "$arg")"
  fi
  args+=("$arg")
done

wine "@out@/share/iscc/ISCC.exe" "${args[@]}"
