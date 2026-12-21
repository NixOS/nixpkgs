{ mkDerivation }:
mkDerivation {
  path = "bin/ln";

  meta = {
    description = "Create hard and symbolic links";
    mainProgram = "ln";
  };
}
