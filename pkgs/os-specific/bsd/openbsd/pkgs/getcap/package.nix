{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/getcap";
  meta = {
    description = "OpenBSD capability database lookup utility";
    license = lib.licenses.isc;
    mainProgram = "getcap";
    platforms = lib.platforms.openbsd;
  };
}
