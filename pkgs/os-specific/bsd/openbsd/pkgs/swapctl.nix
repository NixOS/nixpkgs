{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/swapctl";

  meta = {
    description = "Manage swap devices and files";
    license = lib.licenses.bsd2;
    mainProgram = "swapctl";
  };
}
