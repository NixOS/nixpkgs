{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  pkg-config,
  ninja,
  nix-update-script,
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
    # Tries to download patches.zip during the build
    (lib.cmakeBool "ARMSX2_EMBED_PATCHES" false)
  ];

  postBuild = "cd bin";

  # shaderc is loaded with dlopen
  postFixup = ''
    patchelf --add-rpath ${lib.getLib shaderc}/lib $out/lib/retroarch/cores/armsx2_libretro.so
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "^([0-9.]+)$"
    ];
  };

  meta = {
    description = "ARMSX2 PlayStation 2 emulator libretro core";
    homepage = "https://github.com/ARMSX2/ARMSX2";
    license = lib.licenses.gpl3Plus;
    platforms = [ "aarch64-linux" ];
  };
})
