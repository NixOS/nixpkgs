{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  coreutils,
  gawk,
  git,
  gnugrep,
  ncurses,
  util-linux,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-quick-stats";
  version = "3.0.0";

  src = fetchFromGitHub {
    repo = "git-quick-stats";
    owner = "git-quick-stats";
    rev = finalAttrs.version;
    sha256 = "sha256-ifJ3Nboq18z8+rLSa03p7T0hGrlzT0hjW4T5m8MZiDo=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installFlags = [
    "PREFIX=${placeholder "out"}"
  ];

  postInstall =
    let
      path = lib.makeBinPath [
        coreutils
        gawk
        git
        gnugrep
        ncurses
        util-linux
      ];
    in
    ''
      wrapProgram $out/bin/git-quick-stats --suffix PATH : ${path}
    '';

  meta = {
    homepage = "https://github.com/git-quick-stats/git-quick-stats";
    description = "Simple and efficient way to access various statistics in git repository";
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.kmein ];
    license = lib.licenses.mit;
    mainProgram = "git-quick-stats";
  };
})
