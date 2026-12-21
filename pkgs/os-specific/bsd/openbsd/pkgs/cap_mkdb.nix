{ mkDerivation }:
mkDerivation {
  path = "usr.bin/cap_mkdb";

  meta = {
    description = "Create capability databases";
    mainProgram = "cap_mkdb";
  };
}
