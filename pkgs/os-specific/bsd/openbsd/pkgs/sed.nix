{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/sed";

  meta = {
    description = "Stream editor";
    license = lib.licenses.bsd3;
    mainProgram = "sed";
  };
}
