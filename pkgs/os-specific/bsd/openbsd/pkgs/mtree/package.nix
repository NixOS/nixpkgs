{ lib, mkDerivation }:
mkDerivation {
  path = "usr.sbin/mtree";

  meta = {
    description = "Map or verify a directory hierarchy";
    license = lib.licenses.bsd3;
    mainProgram = "mtree";
  };
}
