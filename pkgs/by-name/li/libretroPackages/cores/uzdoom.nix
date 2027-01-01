{
  lib,
  bzip2,
  cmake,
  fetchFromGitLab,
  glib,
  libsndfile,
  libvpx,
  libwebp,
  libx11,
  mkLibretroCore,
  mpg123,
  openal,
  pkg-config,
  python3,
  stdenv,
  # Whether to include brightmaps, widescreen graphics and fonts, which are
  # based on copyrighted game content and must not be sold
  enableUnfree ? false,
}:
mkLibretroCore {
  core = "uzdoom";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitLab {
    domain = "git.libretro.com";
    owner = "libretro";
    repo = "uzdoom";
    rev = "a1b4c5f09288a30881d88c592e6f1b6263c581e1";
    hash = "sha256-zE5qaK4+jm5Lxl2ypWnpCOt3Wc105X8G2XBHCmBHxj0=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  extraBuildInputs = [
    bzip2
    libsndfile
    libvpx
    libwebp
    mpg123
    # The core mixes in memory. The PipeWire backend crashes RetroArch on exit
    (openal.override { pipewireSupport = false; })
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib
    libx11
  ];

  makefile = "Makefile";

  # Use the system audio libraries instead of downloading them
  postPatch = ''
    substituteInPlace CMakeLists.txt --replace-fail "libretro_build_audio()" ""
    substituteInPlace libraries/ZMusic/source/CMakeLists.txt \
      --replace-fail "if(ENABLE_LIBRETRO)" "if(FALSE)"

    # Look for the optional files in $out after RetroArch's system directory
    substituteInPlace src/common/utility/findfile.cpp --replace-fail \
      'return _BaseFileSearch("", file, ext, lookfirstinprogdir, config);' \
      'if (auto result = _BaseFileSearch("", file, ext, lookfirstinprogdir, config)) return result;
      return _BaseFileSearch("${placeholder "out"}/share/uzdoom", file, ext, false, nullptr);'
    substituteInPlace src/common/audio/music/i_soundfont.cpp \
      --replace-fail '$PROGDIR/soundfonts/' '${placeholder "out"}/share/uzdoom/soundfonts/'
  ''
  # Built without Vulkan on Darwin, but still requested when RetroArch prefers it
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/common/platform/libretro/retro_core.cpp --replace-fail \
      "UseVulkan = preferred == RETRO_HW_CONTEXT_VULKAN;" "UseVulkan = false;"
  '';

  cmakeFlags = [
    (lib.cmakeBool "BUILD_NONFREE" enableUnfree)
    (lib.cmakeBool "DYN_MPG123" false)
    (lib.cmakeBool "DYN_OPENAL" false)
    (lib.cmakeBool "DYN_SNDFILE" false)
    (lib.cmakeBool "ENABLE_LIBRETRO" true)
    (lib.cmakeBool "ENABLE_LIBRETRO_STATIC_LIBVPX" false)
    (lib.cmakeBool "FORCE_INTERNAL_WEBP" false)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "OPENAL_INCLUDE_DIR" "${openal}/include/AL")
    (lib.cmakeFeature "OPENAL_LIBRARY" "${openal}/lib/libopenal.dylib")
  ];

  postInstall = ''
    install -Dm644 -t $out/share/uzdoom lights.pk3 ${lib.optionalString enableUnfree "brightmaps.pk3 game_widescreen_gfx.pk3"}
    install -Dm644 -t $out/share/uzdoom/soundfonts ../soundfont/uzdoom.sf2
  '';

  meta = {
    description = "Port of UZDoom to libretro";
    homepage = "https://git.libretro.com/libretro/uzdoom";
    license = [
      lib.licenses.gpl3Plus
    ]
    ++ lib.optional enableUnfree lib.licenses.unfreeRedistributable;
  };
}
