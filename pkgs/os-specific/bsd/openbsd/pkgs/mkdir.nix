{ lib, mkDerivation }:
mkDerivation {
  path = "bin/mkdir";

  meta = {
    description = "Create directories";
    license = lib.licenses.bsd3;
    mainProgram = "mkdir";
  };
}
