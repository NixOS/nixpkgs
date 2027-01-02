{ lib, mkDerivation }:
mkDerivation {
  path = "bin/cp";

  meta = {
    description = "Copy files and directories";
    license = lib.licenses.bsd3;
    mainProgram = "cp";
  };
}
