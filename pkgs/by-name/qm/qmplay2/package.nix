{
  lib,
  stdenv,
  alsa-lib,
  callPackage,
  cmake,
  ffmpeg,
  fribidi,
  game-music-emu,
  libxdmcp,
  libx11,
  libxv,
  libass,
  libcddb,
  libcdio,
  libpulseaudio,
  libsidplayfp,
  libva,
  libxcb,
  ninja,
  pkg-config,
  shaderc,
  qt5,
  qt6,
  taglib,
  vulkan-headers,
  vulkan-tools,
  deno,
  expat,
  libmpg123,
  libogg,
  libopenmpt,
  libsysprof-capture,
  libvorbis,
  pipewire,
  rubberband,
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
    chmod --recursive 744 qmvk
    popd

    # Use yt-dlp in nixpkgs
    substituteInPlace src/qmplay2/YouTubeDL.cpp \
      --replace-fail 'QMPlay2Core.getSettingsDir() + getYtDlpFileName()' \
                      '"${lib.getExe yt-dlp}"' \
      --replace-fail 'if (!getCustomFilePath().isEmpty())' \
                      'if (true) // nix managed' \
      --replace-fail 'tr("\"youtube-dl\" has been successfully updated!")' \
                      'tr("\"yt-dlp\" is managed by your package manager, please update your system")' \
      --replace-fail 'if (QMPlay2Core.getSettings().getBool("YtDl/DontAutoUpdate"))' \
                      'if (true) // nix managed'

    substituteInPlace src/gui/MainWidget.cpp \
      --replace-fail \
        'if (settings.getBool("AutoUpdates"))' \
        'if (false) // nix disabled, updates are managed by nixpkgs'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    shaderc
  ]
  ++ lib.optionals (qtVersion == "6") [ qt6.wrapQtAppsHook ]
  ++ lib.optionals (qtVersion == "5") [ qt5.wrapQtAppsHook ];

  buildInputs = [
    alsa-lib
    ffmpeg
    fribidi
    game-music-emu
    libxdmcp
    libxv
    libx11
    libass
    libcddb
    libcdio
    libpulseaudio
    libsidplayfp
    libva
    libxcb
    taglib
    vulkan-headers
    vulkan-tools
    deno
    expat
    libmpg123
    libogg
    libopenmpt
    libsysprof-capture
    libvorbis
    pipewire
  ]
  ++ lib.optionals (qtVersion == "6") [
    rubberband
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qttools
  ]
  ++ lib.optionals (qtVersion == "5") [
    qt5.qtbase
    qt5.qtdeclarative
    qt5.qttools
  ];

  cmakeFlags = lib.optionals (qtVersion == "5") [
    (lib.cmakeBool "BUILD_WITH_QT6" false)
  ];

  strictDeps = true;

  # Because we think it is better to use only lowercase letters!
  # But sometimes we come across case-insensitive filesystems...
  postInstall = ''
    [ -e $out/bin/qmplay2 ] || ln -s $out/bin/QMPlay2 $out/bin/qmplay2

    wrapQtApp $out/bin/qmplay2 \
      --prefix PATH : ${lib.makeBinPath [ deno ]}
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
