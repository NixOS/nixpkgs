{
  lib,
  stdenv,
  cmake,
  darwin,
  fetchFromGitHub,
  libGL,
  libGLU,
  libx11,
  mkLibretroCore,
  moltenvk,
}:
mkLibretroCore {
  core = "citra";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "citra";
    rev = "ffd1281b76c0bc1ef3f71c711eed8f2a2b8d1ad3";
    hash = "sha256-OLrtXc63/TnE5SV6tJCqUoLgsm9r4e2Xfoh5FlJsom4=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";

  extraBuildInputs = [
    libGL
    libGLU
    libx11
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ moltenvk ];

  extraNativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.bootstrap_cmds ];

  # https://github.com/libretro/citra/blob/a0483e9abe8134ae6b290cdca7d49cb77689f05b/.gitlab-ci.yml#L6
  cmakeFlags = with lib.strings; [
    (cmakeBool "ENABLE_TESTS" false)
    (cmakeBool "ENABLE_DEDICATED_ROOM" false)
    (cmakeBool "ENABLE_SDL2" false)
    (cmakeBool "ENABLE_QT" false)
    (cmakeBool "ENABLE_WEB_SERVICE" false)
    (cmakeBool "ENABLE_SCRIPTING" false)
    (cmakeBool "ENABLE_OPENAL" false)
    (cmakeBool "ENABLE_LIBUSB" false)
    (cmakeBool "CITRA_ENABLE_BUNDLE_TARGET" false)
    (cmakeBool "CITRA_WARNINGS_AS_ERRORS" false)
    (cmakeBool "USE_SYSTEM_MOLTENVK" true)
    # glslang's SPIR-V optimizer needs SPIRV-Tools, which is not vendored
    (cmakeBool "ENABLE_OPT" false)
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
  ];

  meta = {
    description = "Port of Citra to libretro";
    homepage = "https://github.com/libretro/citra";
    license = lib.licenses.gpl2Plus;
  };
}
