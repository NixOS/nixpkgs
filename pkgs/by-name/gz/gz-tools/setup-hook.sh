# shellcheck shell=bash

_addGzConfigPath() {
  if [ -d "$1/share/gz" ]; then
    addToSearchPath GZ_CONFIG_PATH "$1/share/gz"
  fi
}

addEnvHooks "$targetOffset" _addGzConfigPath
