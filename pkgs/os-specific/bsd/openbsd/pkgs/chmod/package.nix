{ lib, mkDerivation }:
mkDerivation {
  path = "bin/chmod";

  patches = [ ./no-sbin.patch ];

  meta = {
    description = "Change file modes, ownership and flags";
    license = lib.licenses.bsd3;
    mainProgram = "chmod";
  };
}
