{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  SDL,
  SDL_mixer,
  SDL_image,
  libmikmod,
  tinyxml,
  unstableGitUpdater,
}:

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
  ];

  buildInputs = [
    SDL
    SDL_mixer
    SDL_image
    libmikmod
    tinyxml
  ];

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
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.all;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
