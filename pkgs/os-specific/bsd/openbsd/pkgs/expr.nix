{ lib, mkDerivation }:
mkDerivation {
  path = "bin/expr";

  meta = {
    description = "Evaluate expressions";
    license = lib.licenses.publicDomain;
    mainProgram = "expr";
  };
}
