{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "biblatex-check";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "Pezmc";
    repo = "BibLatex-Check";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-JBrmJHkCU20oE5+ifmE0OGqroisiDyHuzAL83MM1bMQ=";
  };

  buildInputs = [ python3 ];

  strictDeps = true;

  installPhase = ''
    install -Dm755 biblatex_check.py $out/bin/biblatex-check
  '';

  meta = {
    description = "Python2/3 script for checking BibLatex .bib files";
    homepage = "https://github.com/Pezmc/BibLatex-Check";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "biblatex-check";
  };
})
