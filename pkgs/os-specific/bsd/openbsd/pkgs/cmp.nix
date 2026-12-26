{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/cmp";

  meta = {
    description = "Compare two files";
    license = lib.licenses.bsd3;
    mainProgram = "cmp";
  };
}
