{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/pkill";

  meta = {
    description = "Find or signal processes by name";
    license = lib.licenses.bsd2;
    mainProgram = "pkill";
  };
}
