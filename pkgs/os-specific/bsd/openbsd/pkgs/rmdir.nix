{ lib, mkDerivation }:
mkDerivation {
  path = "bin/rmdir";

  meta = {
    description = "Remove empty directories";
    license = lib.licenses.bsd3;
    mainProgram = "rmdir";
  };
}
