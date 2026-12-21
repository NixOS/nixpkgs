{ mkDerivation }:
mkDerivation {
  path = "bin/mv";

  meta = {
    description = "Move or rename files";
    mainProgram = "mv";
  };
}
