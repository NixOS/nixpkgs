{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  common-updater-scripts,
  curl,
  gawk,
  glslang,
  libevdev,
  libGL,
  libGLU,
  libx11,
  libxcb,
  libxcb-util,
  libxext,
  libxi,
  libxinerama,
  libxrandr,
  mkLibretroCore,
  nix,
  pkg-config,
  udev,
  unstableGitUpdater,
  writeShellApplication,
}:
let
  # Kept in sync with GIT_TAG in Externals/mGBA/CMakeLists.txt by the updateScript below
  mgba-src = fetchFromGitHub {
    owner = "mgba-emu";
    repo = "mgba";
    rev = "0b40863f64d0940f333fa1c638e75f86f8a26a33";
    hash = "sha256-ZyeLpAXFDGhuAd55hOZSEdaBEI3yuuJgUwgqVS7YkdA=";
  };
in
mkLibretroCore {
  core = "dolphin";
  version = "0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "dolphin";
    rev = "5340d34335548e43f7b72ba7e2ac4b0376333498";
    hash = "sha256-1hzKnTwbP+f5pmpe8Ic0LJQA9kCu/vWjYMHe4bV17eY=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    curl
    pkg-config
  ];

  extraBuildInputs = [
    glslang
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libGLU
    libevdev
    libx11
    libxcb
    libxcb-util
    libxext
    libxi
    libxinerama
    libxrandr
    udev
  ];

  makefile = "Makefile";

  cmakeFlags = with lib.strings; [
    (cmakeBool "ENABLE_LTO" true)
    (cmakeBool "ENABLE_NOGUI" false)
    (cmakeBool "ENABLE_QT" false)
    (cmakeBool "ENABLE_TESTS" false)
    (cmakeBool "LIBRETRO" true)
    (cmakeBool "USE_SHARED_ENET" false)
    # Workaround the following error:
    # > CMake Error at 3rdparty/libzip/libzip/CMakeLists.txt:1 (cmake_minimum_required):
    # > Compatibility with CMake < 3.5 has been removed from CMake.
    #
    # > Update the VERSION argument <min> value.  Or, use the <min>...<max> syntax
    # > to tell CMake that the project requires at least <min> but has been updated
    # > to work with policies introduced by <max> or earlier.
    #
    # > Or, add -DCMAKE_POLICY_VERSION_MINIMUM=3.5 to try configuring anyway.
    (cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5")
    (cmakeFeature "FETCHCONTENT_SOURCE_DIR_MGBA" "${mgba-src}")
  ];

  passthru = {
    inherit mgba-src; # For updateScript to use.

    updateScript = lib.getExe (writeShellApplication {
      name = "update-libretro-dolphin";
      runtimeInputs = [
        common-updater-scripts
        gawk
        nix
      ];
      text = ''
        ${lib.escapeShellArgs (unstableGitUpdater {
          hardcodeZeroVersion = true;
        })}

        src=$(nix-build --no-out-link -A "$UPDATE_NIX_ATTR_PATH.src")
        rev=$(awk '$1 == "GIT_TAG" { print $2 }' "$src/Externals/mGBA/CMakeLists.txt")
        if [[ ! "$rev" =~ ^[0-9a-f]{40}$ ]]; then
          echo "error: expected one commit hash as GIT_TAG in Externals/mGBA/CMakeLists.txt, got '$rev'" >&2
          exit 1
        fi

        if [[ "$rev" != "$(nix-instantiate --eval --raw -A "$UPDATE_NIX_ATTR_PATH.mgba-src.rev")" ]]; then
          update-source-version "$UPDATE_NIX_ATTR_PATH" --ignore-same-version --source-key=mgba-src --rev="$rev"
        fi
      '';
    });
  };

  meta = {
    description = "Port of Dolphin to libretro";
    homepage = "https://github.com/libretro/dolphin";
    license = lib.licenses.gpl2Plus;
  };
}
