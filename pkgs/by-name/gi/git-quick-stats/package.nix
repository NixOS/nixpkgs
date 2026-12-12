{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  bashNonInteractive,
  coreutils,
  gawk,
  git,
  gnugrep,
  ncurses,
  util-linux,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-quick-stats";
  version = "2.11.0";

  src = fetchFromGitHub {
    repo = "git-quick-stats";
    owner = "git-quick-stats";
    rev = finalAttrs.version;
    sha256 = "sha256-QWWIRhQ7OYtNoaApb+6B80NASngsjcZL7whpQF2Lpus=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  # Shebang of git-quick-stats
  buildInputs = [ bashNonInteractive ];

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
