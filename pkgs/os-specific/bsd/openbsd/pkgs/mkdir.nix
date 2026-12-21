{ mkDerivation }:
mkDerivation {
  path = "bin/mkdir";

  meta = {
    description = "Create directories";
    mainProgram = "mkdir";
  };
}
