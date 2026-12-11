{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,

  # nativeBuildInputs
  cmake,
  ninja,
  pkg-config,
  wrapGAppsHook3,

  # buildInputs
  alsa-lib,
  alsa-plugins,
  ffmpeg,
  flac,
  freetype,
  qt6,
  lame,
  libogg,
  libopus,
  libopusenc,
  libpulseaudio,
  libsndfile,
  libvorbis,
  mnxdom,
  pipewire,
  portaudio,
  portmidi,
  pugixml,
  utf8cpp,

  # passthru tests
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "musescore";
  version = "4.7.7";

  src = fetchFromGitHub {
    owner = "musescore";
    repo = "MuseScore";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kOKTkloBBW1sbR8JKM87KsSvCRGabOuKQwtbeq9JErI=";
  };

  patches = [
    # Fix for https://github.com/musescore/MuseScore/issues/34091 also reported
    # downstream at: https://github.com/NixOS/nixpkgs/issues/540783. PR not
    # accepted upstream, see: https://github.com/musescore/MuseScore/pull/34204
    (fetchpatch {
      url = "https://github.com/musescore/MuseScore/commit/f273501e418842351c4bda10cce32b0e329eaff1.patch";
      hash = "sha256-zrZRzeAHSFGtCuw/o4A3b1Blbo3FxKGxw1UDu9IggzY=";
    })
    # Fixes the build with Qt >= 6.12, see the patch's comment. Not sent or
    # reported upstream, because upstream doesn't seem to like to handle
    # Qt-related build issues, see
    # https://github.com/musescore/MuseScore/pull/34204
    ./qmlcachegen-unity-build.diff
  ];

  cmakeFlags = [
    (lib.cmakeFeature "MUSE_APP_BUILD_MODE" "release")
    # Disable the build and usage of the `/bin/crashpad_handler` utility - it's
    # not useful on NixOS, see:
    # https://github.com/musescore/MuseScore/issues/15571
    (lib.cmakeBool "MUSE_MODULE_DIAGNOSTICS_CRASHPAD_CLIENT" false)
    # Don't build unit tests unless we are going to run them.
    (lib.cmakeBool "MUSE_ENABLE_UNIT_TESTS" finalAttrs.finalPackage.doCheck)
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Also enables QT_ADD_WEBSOCKET in SetupConfigure.cmake. Upstream's release
    # CI sets this for their binaries, and MuseScore only builds the plugin
    # WebSocket API (`MuseApi.Websocket`) with it; plugins that talk to external
    # tools over WebSocket need that API.
    (lib.cmakeBool "MUSE_MODULE_NETWORK_WEBSOCKET" true)
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Upstream defaults this to OFF outside their CI builds
    (lib.cmakeBool "MUSE_MODULE_AUDIO_PIPEWIRE" stdenv.hostPlatform.isLinux)
  ]
  # Use our versions of system libraries, see:
  # https://github.com/musescore/MuseScore/issues/11572
  ++ map (l: lib.cmakeBool "MUE_COMPILE_USE_SYSTEM_${l}" true) [
    "FREETYPE"
    "HARFBUZZ"
    "MNXDOM"
    # Implies also OPUS
    "OPUSENC"
    "FLAC"
    "PUGIXML"
    "LAME"
    "UTF8CPP"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # https://github.com/musescore/MuseScore/issues/33467
    (lib.cmakeBool "MUE_BUILD_MACOS_INTEGRATION" false)
  ];

  qtWrapperArgs =
    lib.optionals (stdenv.hostPlatform.isLinux) [
      "--set"
      "ALSA_PLUGIN_DIR"
      "${alsa-plugins}/lib/alsa-lib"
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
      # There are some issues with using the wayland backend, see:
      # https://musescore.org/en/node/321936
      "--set-default"
      "QT_QPA_PLATFORM"
      "xcb"
    ];

  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  dontWrapGApps = true;

  nativeBuildInputs = [
    cmake
    qt6.qttools
    qt6.wrapQtAppsHook
    ninja
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # Since https://github.com/musescore/MuseScore/pull/13847/commits/685ac998
    # GTK3 is needed for file dialogs. Fixes crash with No GSettings schemas error.
    wrapGAppsHook3
  ];

  buildInputs = [
    flac
    freetype
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtnetworkauth
    qt6.qtscxml
    qt6.qtsvg
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    qt6.qtwebsockets
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    qt6.qtwebsockets
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    lame
    libogg
    libopus
    libopusenc
    libpulseaudio
    libsndfile
    libvorbis
    mnxdom
    portaudio
    portmidi
    pugixml
    utf8cpp
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    pipewire
    qt6.qtwayland
  ];

  # Put the default, `$prefix/lib` directory to look for ffmpeg shared objects,
  # Nixpkgs' provided ffmpeg, for both MacOS & Linux. Note that upstream uses
  # the /usr/lib/x86_64-linux-gnu location for any Linux (e.g aarch64 too).
  preConfigure = ''
    substituteInPlace src/framework/media/internal/ffmpegutils.cpp \
      --replace-fail "/usr/lib/x86_64-linux-gnu" "${lib.getLib ffmpeg}/lib" \
      --replace-fail "/opt/homebrew/lib" "${lib.getLib ffmpeg}/lib" \
  '';

  strictDeps = true;
  __structuredAttrs = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications"
    mv "$out/mscore.app" "$out/Applications/mscore.app"
    mkdir -p $out/bin
    ln -s $out/Applications/mscore.app/Contents/MacOS/mscore $out/bin/mscore
  '';

  # muse-sounds-manager installs Muse Sounds sampler libMuseSamplerCoreLib.so.
  # It requires that argv0 of the calling process ends with "/mscore" or "/MuseScore-4".
  # We need to ensure this in two cases:
  #
  # 1) when the user invokes MuseScore as "mscore" on the command line or from
  #    the .desktop file, and the normal argv0 is "mscore" (no "/");
  # 2) when MuseScore invokes itself via File -> New, and the normal argv0 is
  #    the target of /proc/self/exe, which in Nixpkgs was "{...}/.mscore-wrapped"
  #
  # In order to achieve (2) we install the final binary as $out/libexec/mscore, and
  # in order to achieve (1) we use makeWrapper without --inherit-argv0.
  #
  # wrapQtAppsHook uses wrapQtApp -> wrapProgram -> makeBinaryWrapper --inherit-argv0
  # so we disable it and explicitly use makeQtWrapper.
  #
  # TODO: check if something like this is also needed for macOS.
  dontWrapQtApps = stdenv.hostPlatform.isLinux;
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p $out/libexec
    mv $out/bin/mscore $out/libexec
    makeQtWrapper $out/libexec/mscore $out/bin/mscore
  '';

  # Don't run bundled upstreams tests, as they require a running X window system.
  doCheck = false;

  passthru.tests.nixos = nixosTests.musescore;

  meta = {
    description = "Music notation and composition software";
    homepage = "https://musescore.org/";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      vandenoever
      doronbehar
      sarunint
    ];
    mainProgram = "mscore";
    platforms = lib.platforms.unix;
  };
})
