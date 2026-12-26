{ lib, mkDerivation }:
mkDerivation {
  path = "bin/hostname";

  meta = {
    description = "Display or set the host name";
    license = lib.licenses.bsd3;
    mainProgram = "hostname";
  };
}
