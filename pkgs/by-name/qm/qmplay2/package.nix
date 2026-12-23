{
  lib,
  stdenv,
  alsa-lib,
  callPackage,
  cmake,
  ffmpeg,
  fribidi,
  game-music-emu,
  libass,
  libcddb,
  libcdio,
  libmpg123,
  libogg,
  libopenmpt,
  libpulseaudio,
  libsidplayfp,
  libsysprof-capture,
  libva,
  libvorbis,
  libx11,
  libxcb,
  libxdmcp,
  libxv,
  ninja,
  pipewire,
  pkg-config,
  qt5,
  qt6,
  rubberband,
  shaderc,
  taglib,
  vulkan-headers,
  yt-dlp,
  # Configurable options
  qtVersion ? "6", # Can be 5 or 6
}:

let
  sources = callPackage ./sources.nix { };
in
assert lib.elem qtVersion [
  "5"
  "6"
];
stdenv.mkDerivation (finalAttrs: {
  pname = sources.qmplay2.pname + "-qt" + qtVersion;
  inherit (sources.qmplay2) version src;

  postPatch = ''
    pushd src
    cp -va ${sources.qmvk.src}/* qmvk/
    popd

    # Use nixpkgs vulkan-headers instead of the empty git submodule
    substituteInPlace CMakeLists.txt \
        --replace-fail 'set(Vulkan_INCLUDE_DIRS "''${CMAKE_SOURCE_DIR}/src/qmplay2/vulkan/headers/include")' \
                       'set(Vulkan_INCLUDE_DIRS "${vulkan-headers}/include")'

    # Use yt-dlp in nixpkgs
    substituteInPlace src/qmplay2/YouTubeDL.cpp \
      --replace-fail 'QMPlay2Core.getSettingsDir() + getYtDlpFileName()' \
                      '"${lib.getExe yt-dlp}"' \
      --replace-fail 'if (!getCustomFilePath().isEmpty())' \
                     'if (true) // nix managed' \
      --replace-fail 'if (QMPlay2Core.getSettings().getBool("YtDl/DontAutoUpdate"))' \
                     'if (true) // nix managed'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    shaderc
  ]
  ++ lib.optionals (qtVersion == "6") [
    qt6.wrapQtAppsHook
    qt6.qttools
  ]
  ++ lib.optionals (qtVersion == "5") [
    qt5.wrapQtAppsHook
    qt5.qttools
  ];

  buildInputs = [
    alsa-lib
    ffmpeg
    fribidi
    game-music-emu
    libass
    libcddb
    libcdio
    libmpg123
    libogg
    libopenmpt
    libpulseaudio
    libsidplayfp
    libsysprof-capture
    libva
    libvorbis
    libx11
    libxcb
    libxdmcp
    libxv
    pipewire
    rubberband
    taglib
  ]
  ++ lib.optionals (qtVersion == "6") [
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    vulkan-headers
  ]
  ++ lib.optionals (qtVersion == "5") [
    qt5.qtbase
    qt5.qtdeclarative
    qt5.qtsvg
  ];

  cmakeFlags = [
    (lib.cmakeBool "USE_GIT_VERSION" false)
    (lib.cmakeBool "USE_UPDATES" false)
  ]
  ++ lib.optionals (qtVersion == "5") [
    (lib.cmakeBool "BUILD_WITH_QT6" false)
  ];

  qtWrapperArgs = [
    # QMPlay2 loads libX11 dynamically.
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    (lib.makeLibraryPath [ libx11 ])
  ];

  strictDeps = true;

  # Because we think it is better to use only lowercase letters!
  # But sometimes we come across case-insensitive filesystems...
  postInstall = ''
    [ -e $out/bin/qmplay2 ] || ln -s $out/bin/QMPlay2 $out/bin/qmplay2
  '';

  passthru = {
    inherit sources;
  };

  meta = {
    homepage = "https://github.com/zaps166/QMPlay2/";
    description = "Qt-based Multimedia player";
    longDescription = ''
      QMPlay2 is a video and audio player. It can play all formats supported by
      FFmpeg and libmodplug (including J2B and SFX). It also supports Audio CD,
      raw files, Rayman 2 music, and chiptunes. It also contains YouTube and
      MyFreeMP3 browser.
    '';
    license = lib.licenses.lgpl3Plus;
    mainProgram = "qmplay2";
    maintainers = with lib.maintainers; [
      kashw2
      ProxyVT
    ];
    platforms = lib.platforms.linux;
  };
})
