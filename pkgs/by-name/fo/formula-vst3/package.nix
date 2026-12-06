{
  alsa-lib,
  boost186,
  cmake,
  copyDesktopItems,
  cpprestsdk,
  fetchFromGitHub,
  fontconfig,
  freetype,
  juce,
  lib,
  libGL,
  libjack2,
  libx11,
  libxcomposite,
  libxcursor,
  libxext,
  libxinerama,
  libxrandr,
  libxrender,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  openssl,
  patchelf,
  patchelfUnstable,
  pkg-config,
  stdenv,
  tinycc,
  writeShellScriptBin,
  xorgproto,
}:

let
  # tcc does not emit a PT_GNU_STACK program header, so the shared objects
  # it produces request an executable stack, which recent kernels refuse to
  # map. Intercept the compiler on the standalone application's PATH and
  # clear the flag on its output, so that compiling formulas at runtime
  # keeps working.
  tcc-noexecstack = writeShellScriptBin "tcc" ''
    out=""
    prev=""
    for arg in "$@"; do
      if [ "$prev" = "-o" ]; then out="$arg"; fi
      prev="$arg"
    done
    ${lib.getBin tinycc}/bin/tcc "$@" || exit $?
    if [ -n "$out" ] && [ -f "$out" ]; then
      ${lib.getBin patchelfUnstable}/bin/patchelf --clear-execstack "$out"
    fi
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "formula-vst3";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "soundspear";
    repo = "formula";
    tag = finalAttrs.version;
    hash = "sha256-dxuG0oQdXipqtSz65SeKXC4d32ZxZUk3Dd+WxMClSAw=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    # Upstream's configure scripts download a JUCE checkout into the source
    # tree and add it with add_subdirectory; use the shared nixpkgs juce
    # package instead.
    ./use-system-juce.patch
  ];

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    juce
    makeWrapper
    patchelf
    pkg-config
  ];

  # cpprestsdk needs the boost::asio io_service API removed in boost 1.87,
  # and formula uses the boost.process v1 API that is no longer the default
  # from boost 1.88 on; boost 1.86 is the last release satisfying both, so
  # formula and cpprestsdk are built against the same boost.
  buildInputs = [
    alsa-lib
    boost186
    cpprestsdk
    fontconfig
    freetype
    libGL
    libjack2
    libx11
    libxcomposite
    libxcursor
    libxext
    libxinerama
    libxrandr
    libxrender
    openssl
    xorgproto
  ];

  cmakeBuildType = "Release";

  cmakeFlags = [
    # Also build the standalone application, not only the VST3 plugin.
    (lib.cmakeFeature "FORMULA_STANDALONE" "1")
  ];

  env = {
    # JUCE, built in-tree, passes `-flto` to the plugins; fat LTO objects
    # keep linking working.
    NIX_CFLAGS_COMPILE = "-ffat-lto-objects";
    # JUCE dlopens these, make sure they are in the rpath.
    NIX_LDFLAGS = toString [
      "-lX11"
      "-lXext"
      "-lXcursor"
      "-lXinerama"
      "-lXrandr"
      "-lXrender"
      "-ljack"
    ];
  };

  desktopItems = [
    (makeDesktopItem {
      name = "formula";
      desktopName = "Formula";
      exec = "Formula";
      icon = "formula";
      comment = "Live-code custom audio effects";
      categories = [
        "AudioVideo"
        "Audio"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 Formula_artefacts/Release/Standalone/Formula $out/bin/Formula
    install -Dm644 ../assets/formula_icon.png $out/share/icons/hicolor/256x256/apps/formula.png
    mkdir -p $out/lib/vst3
    cp -r Formula_artefacts/Release/VST3/Formula.vst3 $out/lib/vst3/

    runHook postInstall
  '';

  postFixup = ''
    find "$out" -name '*.so' -exec patchelf --add-rpath "${
      lib.makeLibraryPath [
        libx11
        libxcursor
        libxext
        libxinerama
        libxrandr
        libxrender
        libGL
        libjack2
      ]
    }" {} +

    # Formula compiles the effects edited in the plugin at runtime with the
    # first C compiler found in PATH (tcc, then clang). The standalone
    # application is wrapped so that the tcc shim above is available; the
    # VST3 plugin inherits the environment of the hosting DAW, which needs
    # to be able to resolve a working C compiler on its own.
    wrapProgram $out/bin/Formula --prefix PATH : ${lib.makeBinPath [ tcc-noexecstack ]}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "VST3 audio effect for live-coding custom DSP inside a DAW";
    longDescription = ''
      Formula is an open-source VST3 and AU plugin to create custom audio
      effects inside a DAW. Effects are written in a C-like language,
      compiled and hot-reloaded at runtime, and can be shared through the
      bundled community catalog.

      The standalone application ships with a tinycc whose output loads on
      recent kernels. The VST3 plugin is loaded by a DAW and inherits its
      environment, so a C compiler (tinycc or clang) must be reachable from
      the DAW's PATH for the runtime compilation to work.
    '';
    homepage = "https://github.com/soundspear/formula";
    changelog = "https://github.com/soundspear/formula/releases/tag/${finalAttrs.version}";
    license = with lib.licenses; [
      boost # formula's own code
      agpl3Only # JUCE that formula is linked against
    ];
    maintainers = with lib.maintainers; [ eymeric ];
    platforms = lib.platforms.linux;
    mainProgram = "Formula";
  };
})
