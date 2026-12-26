{ lib, mkDerivation }:
mkDerivation {
  path = "bin/stty";

  meta = {
    description = "Display or change terminal settings";
    license = lib.licenses.bsd3;
    mainProgram = "stty";
  };
}
