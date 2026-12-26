{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  pkg-config,
  ninja,
  llvmPackages,
  curl,
  dbus,
  fontconfig,
  freetype,
  libjpeg,
  libpcap,
  libpng,
  libwebp,
  lz4,
  plutosvg,
  plutovg,
  sdl3,
  shaderc,
  udev,
  vulkan-headers,
  zlib,
  zstd,
}:
# ARMSX2's ARM64 code requires Clang for __attribute__((preserve_most))
(mkLibretroCore.override { stdenv = llvmPackages.stdenv; }) (finalAttrs: {
  core = "armsx2";
  version = "3.0.4";

  src = fetchFromGitHub {
    owner = "ARMSX2";
    repo = "ARMSX2";
    tag = finalAttrs.version;
    hash = "sha256-4674UJfkF9GqcJMKwwysZv/tMDUpYNAnXTbxeEgO12A=";
  };

  extraNativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  # all of these are required even when building for libretro
  # see cmake/SearchForStuff.cmake
  extraBuildInputs = [
    curl
    dbus
    fontconfig
    freetype
    libjpeg
    libpcap
    libpng
    libwebp
    lz4
    plutosvg
    plutovg
    sdl3
    shaderc
    udev
    vulkan-headers
    zlib
    zstd
  ];

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_LIBRETRO" true)
    (lib.cmakeBool "ENABLE_QT_UI" false)
    (lib.cmakeBool "ENABLE_SDL_FRONTEND" false)
    (lib.cmakeBool "ENABLE_GSRUNNER" false)
    (lib.cmakeBool "ENABLE_TESTS" false)
    (lib.cmakeBool "ENABLE_RECOMPILER_TEST_HOOKS" false)
    (lib.cmakeBool "ENABLE_SETCAP" false)
    (lib.cmakeBool "USE_BACKTRACE" false)
    (lib.cmakeBool "X11_API" false)
    (lib.cmakeBool "WAYLAND_API" false)
    (lib.cmakeBool "DISABLE_ADVANCE_SIMD" true)
    (lib.cmakeBool "CMAKE_DISABLE_PRECOMPILE_HEADERS" true)
    (lib.cmakeBool "PACKAGE_MODE" true)
    (lib.cmakeFeature "ARMSX2_VERSION" finalAttrs.version)
  ];

  postBuild = "cd bin";

  meta = {
    description = "ARMSX2 PlayStation 2 emulator libretro core";
    homepage = "https://github.com/ARMSX2/ARMSX2";
    license = lib.licenses.gpl3Only;
    platforms = [ "aarch64-linux" ];
  };
})
