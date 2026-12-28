{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  autoconf,
  automake,
  copyDesktopItems,
  desktopToDarwinBundle,
  makeDesktopItem,
  pkg-config,
  SDL,
  SDL_mixer,
  SDL_image,
  libmikmod,
  tinyxml,
  unstableGitUpdater,
}:

let
  # upstream has no icon; Debian's is GPL-3+ like the game
  icon = fetchurl {
    url = "https://salsa.debian.org/games-team/tecnoballz/-/raw/5dc24424bacf06f69daf428963cd59f0d87d8145/debian/tecnoballz.xpm";
    hash = "sha256-2i5mDXxZNWx8Gh58g6oh6lLHlqt4fzMHr9Y4/YqcAuM=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "tecnoballz";
  version = "0.93.1-unstable-2016-05-14";

  src = fetchFromGitHub {
    owner = "brunonymous";
    repo = "tecnoballz";
    rev = "921c5c0ef8e245d5f7cf87dce19d89167413abf1";
    hash = "sha256-dzu/A5fYLrJ87Q4VlelZB8P0uzhMHQSNfwJxDjWPtxg=";
  };

  nativeBuildInputs = [
    autoconf
    automake
    copyDesktopItems
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];

  buildInputs = [
    SDL
    SDL_mixer
    SDL_image
    libmikmod
    tinyxml
  ];

  patches = [
    # https://github.com/brunonymous/tecnoballz/pull/4
    ./xdg-dirs.patch
  ];

  # The data directory src/TecnoballZ clashes with the tecnoballz binary on
  # case-insensitive file systems, so build it under another name
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/Makefile.am \
      --replace-fail "games_PROGRAMS = tecnoballz" "games_PROGRAMS = tecnoballz-bin"
    sed -i 's/^tecnoballz_/tecnoballz_bin_/' src/Makefile.am
  '';

  preConfigure = ''
    ./bootstrap
  '';

  installFlags = [
    # Default is $(out)/games
    "gamesdir=$(out)/bin"
    # We set the scoredir to $TMPDIR at install time.
    # Otherwise it will try to write in /var/games at install time
    "scoredir=$(TMPDIR)"
  ];

  postInstall = ''
    install -Dm644 ${icon} $out/share/icons/hicolor/32x32/apps/tecnoballz.xpm
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mv $out/bin/tecnoballz-bin $out/bin/tecnoballz

    # desktopToDarwinBundle skips scaling once it finds the 32x32 icon, so
    # give it every size; point filtering keeps the pixel art sharp
    for size in 16 32 128 256 512; do
      for scale in 1 2; do
        [[ $size$scale == 321 ]] && continue
        dir=''${size}x''${size}
        [[ $scale == 2 ]] && dir+=@2
        px=$((size * scale))
        mkdir -p $out/share/icons/hicolor/$dir/apps
        magick ${icon} -filter point -resize ''${px}x''${px} \
          $out/share/icons/hicolor/$dir/apps/tecnoballz.png
      done
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "tecnoballz";
      exec = "tecnoballz";
      icon = "tecnoballz";
      desktopName = "TecnoballZ";
      comment = "Play an Arkanoid-like game";
      categories = [
        "Game"
        "ArcadeGame"
      ];
      keywords = [
        "arkanoid"
        "arcade"
        "futuristic"
        "amiga"
      ];
    })
  ];

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    homepage = "https://linux.tlk.fr/games/TecnoballZ/";
    downloadPage = "https://linux.tlk.fr/games/TecnoballZ/download/";
    description = "Brick breaker game with a sophisticated system of weapons and bonuses";
    mainProgram = "tecnoballz";
    longDescription = ''
      A exciting Brick Breaker with 50 levels of game and 11 special levels,
      distributed on the 2 modes of game to give the player a sophisticated
      system of attack weapons with an enormous power of fire that can be build
      by gaining bonuses. Numerous decors, musics and sounds complete this great
      game. This game was ported from the Commodore Amiga.
    '';
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      fgaz
      iedame
    ];
    platforms = lib.platforms.all;
  };
})
