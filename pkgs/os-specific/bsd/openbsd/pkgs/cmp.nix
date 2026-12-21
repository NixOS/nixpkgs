{ mkDerivation }:
mkDerivation {
  path = "usr.bin/cmp";

  meta = {
    description = "Compare two files";
    mainProgram = "cmp";
  };
}
