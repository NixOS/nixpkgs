# shellcheck shell=bash

janetBundleInstallHook() {
  echo "Executing janetBundleInstallHook"

  runHook preInstall

  target=$out/lib/janet

  # Janet expects the last element in JANET_PATH to be the syspath, and we want
  # $target to become the new syspath for this install.
  export JANET_PATH="${JANET_PATH:+$JANET_PATH:}$target"

  mkdir -p "$target/bundle"
  local -a dependencies=()
  concatTo dependencies propagatedBuildInputs
  local path bundle destination
  for path in "${dependencies[@]}"; do
    for bundle in "$path/lib/janet/bundle/"*; do
      [[ -d "$bundle" && -r "$bundle/manifest.jdn" ]] || continue
      destination="$target/bundle/$(basename "$bundle")"
      if [[ -e "$destination" || -L "$destination" ]]; then
        if [[ ! "$destination" -ef "$bundle" ]]; then
          echo "Conflicting Janet bundle: $bundle and $destination" >&2
          return 1
        fi
      else
        ln -s "$(readlink -f "$bundle")" "$destination"
      fi
    done
  done
  janet --install .

  if [ -d "$target/bin" ]; then
    ln -s "$target/bin" "$out"
  fi

  if [ -d "$target/man" ]; then
    ln -s "$target/man" "$out"
  fi

  runHook postInstall

  echo "Finished janetBundleInstallHook"
}

if [ -z "${installPhase-}" ]; then
  installPhase=janetBundleInstallHook
fi
