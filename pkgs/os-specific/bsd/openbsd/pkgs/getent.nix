{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/getent";

  meta = {
    description = "Look up entries in administrative databases";
    license = lib.licenses.bsd2;
    mainProgram = "getent";
  };
}
