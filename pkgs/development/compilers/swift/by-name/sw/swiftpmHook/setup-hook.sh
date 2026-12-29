# shellcheck shell=bash

swiftpm_addCVars() {
    swiftLibDir='.*/lib/swift\(_static\)?/\(host\|@swiftPlatform@\)\(/plugins\|/plugins/testing\|/testing\)?$'
    while IFS= read -d "" d; do
        # Avoid adding paths that have already been added
        if [[ "${swiftpmFlags-}" =~ \ $d\  ]]; then
            continue
        fi
        # Only add the folder if it actually contains Swift modules.
        if [ -n "$(ls "$d"/*.swiftmodule)" ]; then
            appendToVar swiftpmFlags -Xswiftc -I -Xswiftc "$d"
        fi
        # Compiler plugins
        if [[ "$d" =~ plugins(/testing)?$ && -n "$(ls "$d"/*@sharedLibrary@)" ]]; then
            pluginServerPath="$1/libexec/swift/plugins"
            if [[ -e "$1/libexec/swift/plugins" && "$(ls "$pluginServerPath" | wc -l)" -eq "1" ]]; then
              # Only one plugin server in `libexec/swift/plugins` is supported for now.
              # Support for more can be added later when it’s needed.
              pluginServerExePath=$(realpath "$pluginServerPath"/*)
              appendToVar swiftpmFlags -Xswiftc -external-plugin-path -Xswiftc "$d#$pluginServerExePath"
            else
              appendToVar swiftpmFlags -Xswiftc -plugin-path -Xswiftc "$d"
            fi
        fi
    done < <(find "$1" -type d -and -regex "$swiftLibDir" -print0)
}

addEnvHooks "$targetOffset" swiftpm_addCVars

# Build using 'swift build'.
swiftpmBuildPhase() {
    runHook preBuild

    local buildCores=1
    if [ "${enableParallelBuilding-1}" ]; then
        buildCores="$NIX_BUILD_CORES"
    fi

    local flagsArray=(
        -j "$buildCores"
        -c "${swiftpmBuildConfig-release}"
    )
    concatTo flagsArray swiftpmFlags swiftpmFlagsArray

    echoCmd 'SwiftPM flags' "${flagsArray[@]}"
    TERM=dumb swift build --disable-sandbox "${flagsArray[@]}"

    runHook postBuild
}

if [ -z "${dontUseSwiftpmBuild-}" ] && [ -z "${buildPhase-}" ]; then
    buildPhase=swiftpmBuildPhase
fi

# Check using 'swift test'.
swiftpmCheckPhase() {
    runHook preCheck

    local buildCores=1
    if [ "${enableParallelBuilding-1}" ]; then
        buildCores="$NIX_BUILD_CORES"
    fi

    local flagsArray=(
        -j "$buildCores"
        -c "${swiftpmBuildConfig-release}"
    )
    concatTo flagsArray swiftpmFlags swiftpmFlagsArray

    if [ "@disableXCTest@" = 1 ]; then
        appendToVar flagsArray --disable-xctest
    fi

    echoCmd 'check flags' "${flagsArray[@]}"
    TERM=dumb swift test --disable-sandbox "${flagsArray[@]}"

    runHook postCheck
}

if [ -z "${dontUseSwiftpmCheck-}" ] && [ -z "${checkPhase-}" ]; then
    checkPhase=swiftpmCheckPhase
fi

# Helper used to find the binary output path.
# Useful for performing the installPhase of swiftpm packages.
swiftpmBinPath() {
    local flagsArray=(
        -c "${swiftpmBuildConfig-release}"
    )
    concatTo flagsArray swiftpmFlags swiftpmFlagsArray

    swift build --show-bin-path "${flagsArray[@]}"
}

# TODO: Support static libraries.
swiftpmInstallPhase() {
    runHook preInstall

    local products=$(swiftpmBinPath)
    while IFS= read -d "" exe; do
        install -D -m 755 "$products/$exe" "${!outputBin}/bin/$exe"
    done < <(swift package dump-package | @jq@ --raw-output0 '.products[] | select(.type | has("executable")) | .name')

    local libsToInstall=()
    local modulesToInstall=()

    while IFS= read -d "" library; do
        if [ -e "$products/lib$library@sharedLibrary@" ]; then
            if isMachO "$products/lib$library@sharedLibrary@"; then
                @install_name_tool@ "$products/lib$library@sharedLibrary@" \
                    -id "${!outputLib}/lib/lib$library@sharedLibrary@"
            fi
            appendToVar libsToInstall "$products/lib$library@sharedLibrary@"
        fi
        if [ -e "$products/$library.swiftmodule" ]; then
            appendToVar modulesToInstall "$products/$library.swiftmodule"
        fi
        if [ -e "$products/Modules/$library.swiftmodule" ]; then
           appendToVar modulesToInstall "$products/Modules/$library.swiftmodule"
        fi
    done < <(swift package dump-package | @jq@ --raw-output0 '.products[] | select(.type | has("library")) | .name')

    if [ -n "${libsToInstall}" ]; then
        install -D -t "${!outputLib}/lib" "${libsToInstall[@]}"
        # Only install modules if there are any library products.
        if [ -n "${modulesToInstall}" ]; then
            mkdir -p "${!outputInclude}/lib/swift/@swiftPlatform@"
            cp -Rv "${modulesToInstall[@]}" "${!outputInclude}/lib/swift/@swiftPlatform@"
        fi
    fi

    runHook postInstall
}

if [ -z "${dontUseSwiftpmInstall-}" ] && [ -z "${installPhase-}" ]; then
    installPhase=swiftpmInstallPhase
fi

# Based on CMake’s setup-hook
makeSwiftPMFindLibs() {
    local -A swiftpmLibFlags
    local var flag pending
    for var in NIX_CFLAGS_COMPILE NIX_LDFLAGS; do
        pending=
        for flag in ${!var-}; do
            if [[ -n $pending && -d $flag ]]; then
                swiftpmLibFlags["$flag"]="-Xcc $pending -Xcc"
                pending=
                continue
            fi
            pending=
            case $flag in
                -I?*) swiftpmLibFlags["${flag:2}"]="-Xcc -I -Xcc" ;;
                -L?*) swiftpmLibFlags["${flag:2}"]="-Xlinker -L -Xlinker" ;;
                -F?*)
                    swiftpmLibFlags["${flag:2}"]="-Xcc -F -Xcc"
                    if [[ $var == NIX_LDFLAGS ]]; then
                        appendToVar swiftpmFlags -Xlinker "$flag"
                    fi
                    ;;
                -isystem|-iframework) pending=$flag ;;
            esac
        done
    done
    for flag in "${!swiftpmLibFlags[@]}"; do
        appendToVar swiftpmFlags ${swiftpmLibFlags["${flag}"]} "$flag"
    done
}

# Collect search paths after preConfigure hooks such as privateFrameworksHook.
preBuildHooks+=(makeSwiftPMFindLibs)
