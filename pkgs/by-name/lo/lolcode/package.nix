{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  doxygen,
  cmake,
  readline,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "lolcode";
  version = "1.3";

  src = fetchFromGitHub {
    owner = "justinmeza";
    repo = "lci";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0ULDfDkTz+kpWhiRR31wTYmx6I0Ac8/Jrfg5fXWtUhA=";
  };

  nativeBuildInputs = [
    pkg-config
    cmake
    doxygen
  ];

  buildInputs = [ readline ];

  # Maybe it clashes with lci scientific logic software package...
  postInstall = "mv $out/bin/lci $out/bin/lolcode-lci";

  meta = {
    homepage = "http://lolcode.org";
    description = "Esoteric programming language";
    longDescription = ''
      LOLCODE is a funny esoteric  programming language, a bit Pascal-like,
      whose keywords are LOLspeak.
    '';
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.quinnputer ];
    mainProgram = "lolcode-lci";
    platforms = lib.platforms.unix;
  };
})
