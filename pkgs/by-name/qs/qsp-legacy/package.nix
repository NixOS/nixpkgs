{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  oniguruma,
}:

stdenv.mkDerivation {
  pname = "qsp-legacy";
  version = "5.7.0-unstable-2026-11-01";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "QSPFoundation";
    repo = "qsp-legacy";
    rev = "02136ee3512a2cf695a7ba044f4ba7cde8513ebe";
    hash = "sha256-h3MQITjqMAd6qJ2snjMf8PQehU7HBRaibYnkuMBehQo=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [ oniguruma ];
  cmakeFlags = [ (lib.cmakeBool "USE_INSTALLED_ONIGURUMA" true) ];

  meta = {
    description = "Legacy Quest Soft Player game engine";
    homepage = "https://github.com/QSPFoundation/qsp-legacy";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.JohnMolotov ];
  };
}
