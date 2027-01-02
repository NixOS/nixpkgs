{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  desktopToDarwinBundle,
  SDL2,
  SDL2_mixer,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "powermanga";
  version = "0.93.1-unstable-2022-02-22";

  src = fetchFromGitHub {
    owner = "brunonymous";
    repo = "Powermanga";
    rev = "da3de33822d02b6c9f8850e630da0401f65344e4";
    hash = "sha256-MKm+vzoZHS8Iu2bFxBHFUtRlFlXJJQli4gFI3ugpJh0=";
  };

  patches = [
    # https://github.com/brunonymous/Powermanga/pull/5
    ./config-dir-size.patch
    # https://github.com/brunonymous/Powermanga/pull/6
    ./xdg-scores.patch
  ];

  # upstream's FindSDL2 splits "-framework Cocoa", so CMake links -lCocoa
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace cmake/sdl2/FindSDL2.cmake \
      --replace-fail 'set(SDL2_LIBRARIES ''${SDL2_LIBRARIES} -framework Cocoa)' \
        'set(SDL2_LIBRARIES ''${SDL2_LIBRARIES} "-framework Cocoa")'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];

  buildInputs = [
    SDL2
    SDL2_mixer
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5")
    (lib.cmakeBool "POWERMANGA_SDL2" true)
    (lib.cmakeBool "USE_SDLMIXER" true)
  ];

  # The game looks for its data in $PREFIX/share/games/powermanga
  env.NIX_CFLAGS_COMPILE = ''-DPREFIX="${placeholder "out"}"'';

  # The CMake build has no install rules
  installPhase = ''
    runHook preInstall

    install -Dm755 powermanga -t $out/bin

    cd ..
    data=$out/share/games/powermanga
    mkdir -p $data
    cp -r data graphics sounds texts $data/
    find $data -name 'Makefile*' -delete
    rm $data/texts/config.ini

    install -Dm644 powermanga.6 -t $out/share/man/man6
    install -Dm644 man/powermanga.fr.6 $out/share/man/fr/man6/powermanga.6

    install -Dm644 powermanga.desktop -t $out/share/applications
    install -Dm644 powermanga.xpm -t $out/share/icons/hicolor/32x32/apps

    runHook postInstall
  '';

  # desktopToDarwinBundle skips scaling once it finds the 32x32 icon, so give
  # it every size; point filtering keeps the pixel art sharp
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    for size in 16 32 128 256 512; do
      for scale in 1 2; do
        [[ $size$scale == 321 ]] && continue
        dir=''${size}x''${size}
        [[ $scale == 2 ]] && dir+=@2
        px=$((size * scale))
        mkdir -p $out/share/icons/hicolor/$dir/apps
        magick powermanga.xpm -filter point -resize ''${px}x''${px} \
          $out/share/icons/hicolor/$dir/apps/powermanga.png
      done
    done
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    homepage = "https://linux.tlk.fr/games/Powermanga/";
    downloadPage = "https://linux.tlk.fr/games/Powermanga/download/";
    description = "Arcade 2D shoot-em-up game";
    mainProgram = "powermanga";
    longDescription = ''
      Powermanga is an arcade 2D shoot-em-up game with 41 levels and more than
      200 sprites. It runs in 320x200 or 640x400 pixels, with Window mode or
      full screen and support for 8, 15, 16, 24, and 32 bpp. As you go through
      the levels, you will destroy enemy spaceships and bosses, collect gems to
      power up your ship and get special powers, helpers and weapons.
    '';
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      fgaz
      iedame
    ];
    platforms = lib.platforms.all;
  };
})
