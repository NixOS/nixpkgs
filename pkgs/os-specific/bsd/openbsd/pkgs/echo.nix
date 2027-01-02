{ lib, mkDerivation }:
mkDerivation {
  path = "bin/echo";

  meta = {
    description = "Write arguments to standard output";
    license = lib.licenses.bsd3;
    mainProgram = "echo";
  };
}
