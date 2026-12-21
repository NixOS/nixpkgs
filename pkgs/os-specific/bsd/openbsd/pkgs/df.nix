{ lib, mkDerivation }:
mkDerivation {
  path = "bin/df";

  meta = {
    description = "Display free disk space";
    license = lib.licenses.bsd3;
    mainProgram = "df";
  };
}
