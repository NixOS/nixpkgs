{
  lib,
  fetchFromSourcehut,
  stdenv,
  curl,
  pkg-config,
  byacc,
  flex,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gcli";
  version = "2.14.1";

  src = fetchFromSourcehut {
    owner = "~herrhotzenplotz";
    repo = "gcli";
    rev = "v${finalAttrs.version}";
    hash = "sha256-DxS04ZYviZT5XsXzF1/6XN+4p2Ekfoe0HyxlYAGVVY4=";
  };

  nativeBuildInputs = [
    pkg-config
    byacc
    flex
  ];
  buildInputs = [ curl ];

  meta = {
    description = "Portable Git(Hub|Lab|ea) CLI tool";
    homepage = "https://herrhotzenplotz.de/gcli/";
    changelog = "https://git.sr.ht/~herrhotzenplotz/gcli/tree/v${finalAttrs.version}/item/Changelog.md";
    license = lib.licenses.bsd2;
    mainProgram = "gcli";
    maintainers = with lib.maintainers; [ kenran ];
    platforms = lib.platforms.unix;
  };
})
