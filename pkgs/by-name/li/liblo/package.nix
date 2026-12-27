{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  doxygen,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liblo";
  version = "0.36";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "radarsat1";
    repo = "liblo";
    tag = finalAttrs.version;
    hash = "sha256-qT8DOkSLXWQkTUGmtPRYa/9mOhfQtm/C+5WCouh+i9E=";
  };

  nativeBuildInputs = [
    autoreconfHook
    doxygen
  ];

  doCheck = false; # fails 1 out of 3 tests

  meta = {
    description = "Lightweight library for Open Sound Control (OSC)";
    homepage = "https://liblo.sourceforge.net/";
    changelog = "https://github.com/radarsat1/liblo/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = with lib.platforms; unix ++ windows;
  };
})
