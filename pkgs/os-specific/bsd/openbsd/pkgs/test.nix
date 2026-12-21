{ mkDerivation }:
mkDerivation {
  path = "bin/test";

  meta = {
    description = "Evaluate conditional expressions";
    mainProgram = "test";
  };
}
