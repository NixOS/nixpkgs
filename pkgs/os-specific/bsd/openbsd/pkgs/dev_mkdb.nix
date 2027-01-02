{ lib, mkDerivation }:
mkDerivation {
  path = "usr.sbin/dev_mkdb";

  meta = {
    description = "Create the device database";
    license = lib.licenses.bsd3;
    mainProgram = "dev_mkdb";
  };
}
