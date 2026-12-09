# shellcheck shell=bash

addJanetBundlePath() {
  # Janet expects the last element in JANET_PATH to be the syspath, so any
  # additional package paths must be inserted before it.
  export JANET_PATH="${JANET_PATH:-@out@/lib/janet}"

  if [[ -d "$1/lib/janet" && "${JANET_PATH:+:${JANET_PATH}:}" != *":$1/lib/janet:"* ]]; then
    export JANET_PATH="$1/lib/janet:$JANET_PATH"
  fi
}

addEnvHooks "$targetOffset" addJanetBundlePath
