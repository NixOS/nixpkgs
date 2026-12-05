# shellcheck shell=bash
# For OBS's plugins on macOS, where OBS loads them as bundles (<name>.plugin).

# OBS's plugin template only configures with Xcode and a recent SDK, or builds
# for both architectures, downloads its dependencies (buildspec), and makes an
# installer package when installed.
obsPluginTemplateHook() {
    local file macos=cmake/macos
    if [ -e $macos/compilerconfig.cmake ]; then
        sed -i -e 's/FATAL_ERROR/DEBUG/' -e '/^ *set(CMAKE_OSX_ARCHITECTURES "arm64;x86_64")$/d' \
            $macos/compilerconfig.cmake
        for file in $macos/buildspec.cmake $macos/resources/create-package.cmake.in; do
            [ ! -e $file ] || echo > $file
        done
        # The template leaves it empty outside CI, and then fails on it.
        appendToVar cmakeFlags -DPLUGIN_BUILD_NUMBER=1
    fi
}

# OBS's CMake helpers install a plugin's bundle at the prefix. wrapOBS takes
# plugins from lib/obs-plugins, as on Linux.
obsPluginBundlesHook() {
    local bundle
    for bundle in "$prefix"/*.plugin; do
        [ -d "$bundle" ] || continue
        mkdir -p "$prefix/lib/obs-plugins"
        rm -rf "$prefix/lib/obs-plugins/${bundle##*/}"
        mv "$bundle" "$prefix/lib/obs-plugins/"
    done
}

postPatchHooks+=(obsPluginTemplateHook)
preFixupHooks+=(obsPluginBundlesHook)
