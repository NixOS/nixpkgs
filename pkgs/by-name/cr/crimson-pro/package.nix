{
  lib,
  stdenv,
  fetchFromGitHub,
  installFonts,
}:

stdenv.mkDerivation {
  pname = "crimson-pro";
  version = "0-unstable-2026-10-08";

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "Fonthausen";
    repo = "CrimsonPro";
    rev = "475ca6a0469ba2bd9c2a3bbf038957099392c04d";
    hash = "sha256-sO5YQaaPqwpaNhuTQyWpH1rBpjHgvqMNkgv5mkGPImA=";
  };

  postPatch = ''
    rm Makefile
    rm -fr old
  '';

  nativeBuildInputs = [ installFonts ];

  meta = {
    homepage = "https://github.com/Fonthausen/CrimsonPro";
    description = "Professionally produced redesign of Crimson by Jacques Le Bailly";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ ncfavier ];
  };
}
