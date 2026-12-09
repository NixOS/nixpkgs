# shellcheck shell=bash

janetBundleInstallHook() {
  echo "Executing janetBundleInstallHook"

  runHook preInstall

  target=$out/lib/janet

  # Janet expects the last element in JANET_PATH to be the syspath, and we want
  # $target to become the new syspath for this install.
  export JANET_PATH="${JANET_PATH:+$JANET_PATH:}$target"

  mkdir -p "$target"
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
