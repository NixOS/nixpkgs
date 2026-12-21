{ mkDerivation }:
mkDerivation {
  path = "bin/sync";

  meta = {
    description = "Flush pending writes to disk";
    mainProgram = "sync";
  };
}
