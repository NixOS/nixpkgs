{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  git,
  perl,
  makeWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-octopus";
  version = "1.4";

  installFlags = [ "prefix=$(out)" ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  # Shebangs of git-octopus, git-conflict and git-apply-conflict-resolution
  buildInputs = [ bashNonInteractive ];

  # perl provides shasum
  postInstall = ''
    for f in $out/bin/*; do
      wrapProgram $f --prefix PATH : ${
        lib.makeBinPath [
          git
          perl
        ]
      }
    done
  '';

  src = fetchFromGitHub {
    owner = "lesfurets";
    repo = "git-octopus";
    rev = "v${finalAttrs.version}";
    sha256 = "14p61xk7jankp6gc26xciag9fnvm7r9vcbhclcy23f4ghf4q4sj1";
  };

  meta = {
    homepage = "https://github.com/lesfurets/git-octopus";
    description = "Continuous merge workflow";
    license = lib.licenses.lgpl3;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.mic92 ];
  };
})
