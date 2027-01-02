{ lib, mkDerivation }:
mkDerivation {
  path = "bin/date";

  meta = {
    description = "Display or set the system clock";
    license = lib.licenses.bsd3;
    mainProgram = "date";
  };
}
