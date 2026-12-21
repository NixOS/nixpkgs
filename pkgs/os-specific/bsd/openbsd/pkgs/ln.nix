{ lib, mkDerivation }:
mkDerivation {
  path = "bin/ln";

  meta = {
    description = "Create hard and symbolic links";
    license = lib.licenses.bsd3;
    mainProgram = "ln";
  };
}
