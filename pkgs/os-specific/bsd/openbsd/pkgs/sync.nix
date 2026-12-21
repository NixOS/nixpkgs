{ lib, mkDerivation }:
mkDerivation {
  path = "bin/sync";

  meta = {
    description = "Flush pending writes to disk";
    license = lib.licenses.bsd3;
    mainProgram = "sync";
  };
}
