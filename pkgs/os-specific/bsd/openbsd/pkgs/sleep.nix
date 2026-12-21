{ lib, mkDerivation }:
mkDerivation {
  path = "bin/sleep";

  meta = {
    description = "Suspend execution for a specified interval";
    license = lib.licenses.bsd3;
    mainProgram = "sleep";
  };
}
