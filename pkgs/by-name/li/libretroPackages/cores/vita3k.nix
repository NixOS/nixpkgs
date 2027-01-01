{
  lib,
  boost,
  clangStdenv,
  cmake,
  curl,
  darwin,
  dbus,
  fetchFromGitHub,
  ffmpeg_7,
  mkLibretroCore,
  moltenvk,
  openssl,
  pkg-config,
  python3,
  sdl3,
}:
mkLibretroCore.override { stdenv = clangStdenv; } (finalAttrs: {
  core = "vita3k";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "vita3k-libretro";
    rev = "5caefdf36a8315d66b107386aa6f7f5e5ce79988";
    hash = "sha256-s73METxq4HPGS6ZXlyoVAQ4DhFTOizhxGFznHf6QiTw=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    pkg-config
    python3
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [
    # mig, for dynarmic's macOS exception handler
    darwin.bootstrap_cmds
  ];

  extraBuildInputs = [
    boost
    curl
    ffmpeg_7
    openssl
    sdl3
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [ dbus ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [ moltenvk ];

  makefile = "Makefile";

  postPatch = ''
    # The system libraries use the shared C++ runtime
    substituteInPlace vita3k/libretro/CMakeLists.txt \
      --replace-fail "target_link_libraries(vita3k_libretro PRIVATE -static-libgcc -static-libstdc++)" "" \
      --replace-fail 'VITA3K_LIBRETRO_COMMIT "unknown"' 'VITA3K_LIBRETRO_COMMIT "${finalAttrs.src.rev}"'

    substituteInPlace external/CMakeLists.txt \
      --replace-fail "add_subdirectory(sdl)" "find_package(SDL3 REQUIRED CONFIG GLOBAL)"

    # Upstream downloads MoltenVK on macOS. The core only needs its headers, at
    # runtime it uses the one from RetroArch
    substituteInPlace external/CMakeLists.txt \
      --replace-fail 'if(NOT EXISTS "''${CMAKE_BINARY_DIR}/external/MoltenVK-macos.tar")' "if(FALSE)" \
      --replace-fail 'if(NOT EXISTS "''${CMAKE_BINARY_DIR}/external/MoltenVK")' "if(FALSE)"

    # Upstream downloads a prebuilt FFmpeg. The AAC decoder uses internal headers
    # of libavcodec that come with it, so the versions must match
    for header in version.h version_major.h; do
      cmp external/ffmpeg/include/libavcodec/$header ${lib.getDev ffmpeg_7}/include/libavcodec/$header
    done
    cat > external/ffmpeg/CMakeLists.txt <<'EOF'
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(FFMPEG REQUIRED IMPORTED_TARGET
      libavformat libavcodec libswscale libavutil libavfilter libswresample)
    add_library(ffmpeg INTERFACE)
    target_include_directories(ffmpeg INTERFACE "''${CMAKE_CURRENT_SOURCE_DIR}/include")
    target_link_libraries(ffmpeg INTERFACE PkgConfig::FFMPEG)
    EOF
  '';

  cmakeFlags = [ (lib.cmakeBool "VITA3K_FORCE_SYSTEM_BOOST" true) ];

  postBuild = "cd lib";

  meta = {
    description = "Port of Vita3K to libretro";
    homepage = "https://github.com/WizzardSK/vita3k-libretro";
    license = lib.licenses.gpl2Plus;
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
