{ lib, mkDerivation }:
mkDerivation {
  path = "bin/mv";

  meta = {
    description = "Move or rename files";
    license = lib.licenses.bsd3;
    mainProgram = "mv";
  };
}
