{ mkDerivation }:
mkDerivation {
  path = "bin/rmdir";

  meta = {
    description = "Remove empty directories";
    mainProgram = "rmdir";
  };
}
