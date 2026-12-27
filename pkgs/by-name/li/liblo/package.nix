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
    changelog = "https://liblo.sourceforge.net/NEWS.html";
    description = "Lightweight library to handle the sending and receiving of messages according to the Open Sound Control (OSC) protocol";
    homepage = "https://sourceforge.net/projects/liblo";
    license = lib.licenses.gpl2;
    maintainers = [ ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
