{ mkDerivation }:
mkDerivation {
  path = "usr.bin/sed";

  meta = {
    description = "Stream editor";
    mainProgram = "sed";
  };
}
