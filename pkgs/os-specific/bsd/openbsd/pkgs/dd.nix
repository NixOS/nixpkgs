{ lib, mkDerivation }:
mkDerivation {
  path = "bin/dd";

  meta = {
    description = "Convert and copy a file";
    license = lib.licenses.bsd3;
    mainProgram = "dd";
  };
}
