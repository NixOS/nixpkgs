{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  makeWrapper,
  curl,
  ncurses,
  gtk3,
  pkg-config,
  scoreDirectory ? "$HOME/.local/share",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dopewars";
  version = "1.7.1";

  src = fetchFromGitHub {
    owner = "benmwebb";
    repo = "dopewars";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3VhpjnuS8kxjvBEOixU/Gk71W4KptYcJQyrFEv+sWic=";
  };

  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    curl
    gtk3
    ncurses
  ];

  patches = [
    # remove the denied setting of setuid bit permission
    ./0001-remove_setuid.patch
  ];

  preConfigure = ''
    substituteInPlace po/Makefile.in.in \
      --replace-fail '$(GMSGFMT) -c --statistics --verbose' '$(GMSGFMT) --statistics --verbose'
  '';

  # run dopewars with -f so that it finds its scoreboard file in ~/.local/share
  postInstall = ''
    wrapProgram $out/bin/dopewars \
      --run 'mkdir -p ${scoreDirectory}' \
      --add-flags '-f ${scoreDirectory}/dopewars.sco'
  '';

  meta = {
    description = "Game simulating the life of a drug dealer in New York";
    homepage = "https://dopewars.sourceforge.io";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ geri1701 ];
    mainProgram = "dopewars";
    platforms = lib.platforms.unix;
  };
})
