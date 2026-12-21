{ mkDerivation }:
mkDerivation {
  path = "bin/expr";

  meta = {
    description = "Evaluate expressions";
    mainProgram = "expr";
  };
}
