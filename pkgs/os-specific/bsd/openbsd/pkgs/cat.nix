{ lib, mkDerivation }:
mkDerivation {
  path = "bin/cat";

  meta = {
    description = "Concatenate and print files";
    license = lib.licenses.bsd3;
    mainProgram = "cat";
  };
}
