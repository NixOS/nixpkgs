{ lib, mkDerivation }:
mkDerivation {
  path = "bin/pwd";

  meta = {
    description = "Print the working directory";
    license = lib.licenses.bsd3;
    mainProgram = "pwd";
  };
}
