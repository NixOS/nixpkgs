{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  libGL,
  libpng,
  libjpeg,
  libx11,
  SDL2_ttf,
  libvorbis,
  gettext,
  physfs,
  curl,
  iconv,
  makeBinaryWrapper,
  copyDesktopItems,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "neverball";
  version = "2026.1-alpha.2";

  src = fetchFromGitHub {
    owner = "Neverball";
    repo = "neverball";
    tag = "neverball-${finalAttrs.version}";
    hash = "sha256-cj0a5/n+6mVC2SnzVnYS4Tr3fAqWpqBAlveP0Woie+Y=";
  };

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    iconv
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    copyDesktopItems
  ];

  buildInputs = [
    libpng
    SDL2
    libGL
    libjpeg
    SDL2_ttf
    libvorbis
    gettext
    physfs
    curl
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    libx11
  ];

  dontPatchELF = true;

  postPatch = ''
    # GitHub source archives do not contain .git, so scripts/version.sh uses this fallback.
    substituteInPlace neverball-version.txt \
      --replace-fail '1.6.0' '${finalAttrs.version}'

    substituteInPlace share/base_config.h Makefile \
      --replace-fail './data' "$out/share/neverball/data" \
      --replace-fail './locale' "$out/share/neverball/locale"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace Makefile --replace-fail '-lvorbisfile' '-lvorbisfile -liconv'
  '';

  # The map generation code requires a writable HOME
  preConfigure = "export HOME=$TMPDIR";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/neverball
    cp -R data locale $out/share/neverball

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      for game in ball putt; do
        app=$out/Applications/Never$game.app
        mkdir -p $app/Contents/{MacOS,Resources}

        cp never$game $app/Contents/MacOS/never$game
        makeWrapper $app/Contents/MacOS/never$game $out/bin/never$game

        sed -e "s/@VERSION@/$version/g" \
            -e "s/Neverball/Never$game/g" \
            -e "s/neverball/never$game/g" \
            dist/macos/Info.plist.in > $app/Contents/Info.plist
        cp dist/macos/neverball.icns $app/Contents/Resources/never$game.icns
      done
    ''}

    cp mapc $out/bin;

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm755 neverball $out/bin/neverball
      install -Dm755 neverputt $out/bin/neverputt

      install -Dm644 dist/neverball.desktop.in $out/share/applications/neverball.desktop
      install -Dm644 dist/neverputt.desktop.in $out/share/applications/neverputt.desktop

      for size in 16 24 32 48 64 128 256 512; do
          install -Dm644 dist/neverputt_''${size}.png \
            $out/share/icons/hicolor/''${size}x''${size}/apps/neverputt.png
      done

      install -Dm644 dist/neverball.metainfo.xml $out/share/metainfo/neverball.metainfo.xml
    ''}

    install -Dm644 dist/neverball.6 $out/share/man/man6/neverball.6
    install -Dm644 dist/neverputt.6 $out/share/man/man6/neverputt.6
    install -Dm644 dist/mapc.1 $out/share/man/man1/mapc.1

    runHook postInstall
  '';

  enableParallelBuilding = true;

  meta = {
    homepage = "https://neverball.org/";
    description = "Tilt the floor to roll a ball";
    changelog = "https://github.com/Neverball/neverball/releases/tag/${finalAttrs.version}";
    license = with lib.licenses; [
      gpl2Plus
      ijg
      mit
      gpl3Only
    ];
    maintainers = with lib.maintainers; [
      Rhys-T
      philocalyst
    ];
    platforms = with lib.platforms; linux ++ darwin;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
