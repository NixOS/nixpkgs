{ lib, mkDerivation }:
mkDerivation {
  path = "bin/ed";

  meta = {
    description = "Line-oriented text editor";
    license = lib.licenses.bsd2;
    mainProgram = "ed";
  };
}
