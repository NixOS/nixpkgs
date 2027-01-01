# shellcheck shell=bash disable=SC2154,SC2164

cargoBuildHook() {
    echo "Executing cargoBuildHook"

    runHook preBuild

    # Profile names can contain dashes, but Cargo expects underscores instead in
    # environment variable names.
    local profile="${cargoBuildType//-/_}"

    # Let stdenv handle stripping, for consistency and to not break
    # separateDebugInfo.
    export "CARGO_PROFILE_${profile@U}_STRIP"=false

    # Do not generate debug info only to strip it in fixupPhase.
    # This does not affect separateDebugInfo, which passes -g to rustc through
    # NIX_RUSTFLAGS and so overrides the profile.
    if [ -z "${dontStrip-}" ]; then
        local debugVarName="CARGO_PROFILE_${profile@U}_DEBUG"
        export "$debugVarName"="${!debugVarName-false}"
    fi

    if [ -n "${buildAndTestSubdir-}" ]; then
        # ensure the output doesn't end up in the subdirectory
        CARGO_TARGET_DIR="$(pwd)/target"
        export CARGO_TARGET_DIR

        pushd "${buildAndTestSubdir}"
    fi

    local flagsArray=(
        "-j" "$NIX_BUILD_CORES"
        "--target" "@rustcTargetSpec@"
        "--offline"
    )

    if [ "${cargoBuildType}" != "debug" ]; then
        flagsArray+=("--profile" "${cargoBuildType}")
    fi

    if [ -n "${cargoBuildNoDefaultFeatures-}" ]; then
        flagsArray+=("--no-default-features")
    fi

    if [ -n "${cargoBuildFeatures-}" ]; then
        flagsArray+=("--features=$(concatStringsSep "," cargoBuildFeatures)")
    fi

    concatTo flagsArray cargoBuildFlags

    echoCmd 'cargoBuildHook flags' "${flagsArray[@]}"
    @setEnv@ cargo build "${flagsArray[@]}"

    if [ -n "${buildAndTestSubdir-}" ]; then
        popd
    fi

    runHook postBuild

    echo "Finished cargoBuildHook"
}

if [ -z "${dontCargoBuild-}" ] && [ -z "${buildPhase-}" ]; then
  buildPhase=cargoBuildHook
fi
