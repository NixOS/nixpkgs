{
  stdenv,
  lib,
  fetchFromGitHub,
  gitUpdater,
  cmake,
  pkg-config,
  alsa-lib,
  freetype,
  fontconfig,
  libGL,
  libjack2,
  libx11,
  libxcursor,
  libxext,
  libxinerama,
  libxrandr,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ob-xf";
  version = "1.1.2";

  src = fetchFromGitHub {
    owner = "surge-synthesizer";
    repo = "OB-Xf";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-43GucEQBrgwsniIfj65B/uIYV81J78VjfZpccEL/kGs=";
  };

  postPatch = ''
    # Upstream derives the fourth CMake version component from the date.
    # Nix's reproducible timestamp can make it negative.
    substituteInPlace CMakeLists.txt \
      --replace-fail 'string(TIMESTAMP DAY_OF_YEAR "%j")' "" \
      --replace-fail 'string(TIMESTAMP YEAR "%Y")' "" \
      --replace-fail 'math(EXPR PART3 "(''${YEAR}-2025)*366 + ''${DAY_OF_YEAR}")' "" \
      --replace-fail 'project(OB-Xf VERSION ${finalAttrs.version}.''${PART3} LANGUAGES C CXX)' \
                     'project(OB-Xf VERSION ${finalAttrs.version} LANGUAGES C CXX)'
    cat > BUILD_VERSION <<EOF
    SST_VERSION_INFO
    cce070f
    v${finalAttrs.version}
    main
    v${finalAttrs.version}
    EOF
  '';

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    alsa-lib
    freetype
    fontconfig
    libGL
    libjack2
    libx11
    libxcursor
    libxext
    libxinerama
    libxrandr
  ];

  enableParallelBuilding = true;

  # JUCE dlopen's x11 at runtime, crashes without it
  env.NIX_LDFLAGS = "-lX11";

  # Fontconfig error: Cannot load default config file: No such file: (null)
  env.FONTCONFIG_FILE = "${fontconfig.out}/etc/fonts/fonts.conf";

  installPhase = ''
    runHook preInstall

    # Factory data (patches, themes) — provided by upstream's install() rule
    cmake --install .

    mkdir -p $out/lib/{vst3,lv2,clap}

    cp -r OB-Xf_artefacts/Release/VST3/OB-Xf.vst3 $out/lib/vst3/
    cp -r OB-Xf_artefacts/Release/LV2/OB-Xf.lv2 $out/lib/lv2/
    cp -r OB-Xf_artefacts/Release/CLAP/OB-Xf.clap $out/lib/clap/

    install -Dm755 OB-Xf_artefacts/Release/Standalone/OB-Xf $out/bin/OB-Xf

    runHook postInstall
  '';

  passthru.updateScript = gitUpdater { };

  meta = {
    description = "Virtual analog synthesizer plug-in inspired by the Oberheim OB-X";
    homepage = "https://surge-synth-team.org/ob-xf/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ magnetophon ];
    mainProgram = "OB-Xf";
  };
})
