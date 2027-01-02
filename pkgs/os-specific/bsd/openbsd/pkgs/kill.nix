{ lib, mkDerivation }:
mkDerivation {
  path = "bin/kill";

  meta = {
    description = "Send signals to processes";
    license = lib.licenses.bsd3;
    mainProgram = "kill";
  };
}
