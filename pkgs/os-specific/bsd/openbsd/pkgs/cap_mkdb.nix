{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/cap_mkdb";

  meta = {
    description = "Create capability databases";
    license = lib.licenses.bsd3;
    mainProgram = "cap_mkdb";
  };
}
