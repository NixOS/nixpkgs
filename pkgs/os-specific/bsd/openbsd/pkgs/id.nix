{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/id";

  meta = {
    description = "Display user and group identities";
    license = lib.licenses.bsd3;
    mainProgram = "id";
  };
}
