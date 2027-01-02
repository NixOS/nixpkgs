{ lib, mkDerivation }:
mkDerivation {
  path = "bin/rm";

  meta = {
    description = "Remove files and directories";
    license = lib.licenses.bsd3;
    mainProgram = "rm";
  };
}
