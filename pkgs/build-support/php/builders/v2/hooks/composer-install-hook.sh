# shellcheck shell=bash

declare -g out
declare -g pname
declare -g composerVendor
declare -g -i composerStrictValidation="${composerStrictValidation:-0}"

declare -g composerNoDev
declare -g composerNoPlugins
declare -g composerNoScripts

declare -ga composerFlags=()

[[ -n "${composerNoDev-1}" ]] && composerFlags+=(--no-dev)
[[ -n "${composerNoPlugins-1}" ]] && composerFlags+=(--no-plugins)
[[ -n "${composerNoScripts-1}" ]] && composerFlags+=(--no-scripts)

preConfigureHooks+=(composerInstallConfigureHook)
preBuildHooks+=(composerInstallBuildHook)
preCheckHooks+=(composerInstallCheckHook)
preInstallHooks+=(composerInstallInstallHook)

fixupOutputHooks+=('if [[ -n "${dontPatchELF-}" ]] && declare -F patchELF > /dev/null; then patchELF "$prefix/bin"; fi')

# shellcheck source=/dev/null
source @phpScriptUtils@

composerInstallConfigureHook() {
  echo "Running phase: composerInstallConfigureHook"

  setComposerRootVersion

  if [[ ! -e "${composerVendor-}" ]]; then
    echo -e "\e[31mERROR: The 'composerVendor' attribute is missing or invalid.\e[0m" >&2
    exit 1
  fi

  install -Dm644 "${composerVendor}"/composer.json .

  if [[ -f "${composerVendor}/composer.lock" ]]; then
    install -Dm644 "${composerVendor}"/composer.lock .
  fi

  if [[ -f "composer.lock" ]]; then
    chmod +w composer.lock
  fi

  chmod +w composer.json

  echo "Finished phase: composerInstallConfigureHook"
}

composerInstallBuildHook() {
  echo "Running phase: composerInstallBuildHook"

  setComposerEnvVariables

  echo -e "\e[32mRestoring Composer vendor directory to '${COMPOSER_VENDOR_DIR}'...\e[0m"
  mkdir -p "${COMPOSER_VENDOR_DIR}"
  cp -a "${composerVendor}/${COMPOSER_VENDOR_DIR}/." "${COMPOSER_VENDOR_DIR}/"
  chmod -R +w "${COMPOSER_VENDOR_DIR}"

  mapfile -t installer_paths < <(jq -r -c 'try((.extra."installer-paths") | keys[])' composer.json)
  for installer_path in "${installer_paths[@]}"; do
    # Remove everything from the first {$...} placeholder onwards
    installer_path="${installer_path%%\{\$*}"
    installer_path="${installer_path%/}"
    if [[ -n "${installer_path}" && -d "${composerVendor}/${installer_path}" ]]; then
      echo -e "\e[32mRestoring custom installer path: ${installer_path}\e[0m"
      mkdir -p "${installer_path}"
      cp -a "${composerVendor}/${installer_path}/." "${installer_path}/"
      chmod -R +w "${installer_path}"
      # Strip out the git repositories
      find "${installer_path}" -name .git -type d -prune -print -exec rm -rf {} ";" || true
    fi
  done

  # Run install when composer.lock is available; otherwise dump the autoloader
  # since composerVendorBuildHook installs with --no-autoloader.
  # e.g., php-codesniffer doesn't need a composer.lock file.
  if [[ -f "composer.lock" ]]; then
    echo -e "\e[32mEnsuring Composer dependencies are locked to 'composer.lock'...\e[0m"
    COMPOSER_DISABLE_NETWORK=1 composer \
      --no-cache \
      --no-interaction \
      --no-progress \
      "${composerFlags[@]}" \
      install
  else
    echo -e "\e[32mNo 'composer.lock' found, dumping Composer autoloader...\e[0m"
    COMPOSER_DISABLE_NETWORK=1 composer \
      --no-cache \
      --no-interaction \
      "${composerFlags[@]}" \
      dump-autoload
  fi

  echo "Finished phase: composerInstallBuildHook"
}

composerInstallCheckHook() {
  echo "Running phase: composerInstallCheckHook"

  checkComposerValidate

  echo "Finished phase: composerInstallCheckHook"
}

composerInstallInstallHook() {
  echo "Running phase: composerInstallInstallHook"

  # Copy the relevant files only in the store.
  mkdir -p "$out"/share/php/"${pname}"
  cp -r . "$out"/share/php/"${pname}"/

  # composer/ca-bundle uses its vendored bundle when it finds no system CA store.
  find "$out"/share/php/"${pname}" -path "*/composer/ca-bundle/res/cacert.pem" \
    -exec ln -sf @caBundle@ {} \;

  # Create symlinks for the binaries.
  mapfile -t BINS < <(jq -r -c 'try (.bin[] | select(test("\\.bat$"; "i")? | not) )' composer.json)
  for bin in "${BINS[@]}"; do
    echo -e "\e[32mInstalling binary: ${bin}\e[0m"
    mkdir -p "$out/bin"
    ln -s "$out/share/php/${pname}/${bin}" "$out/bin/$(basename "$bin")"
  done

  echo "Finished phase: composerInstallInstallHook"
}
