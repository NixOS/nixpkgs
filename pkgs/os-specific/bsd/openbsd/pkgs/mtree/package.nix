{ mkDerivation }:
mkDerivation {
  path = "usr.sbin/mtree";

  meta = {
    description = "Map or verify a directory hierarchy";
    mainProgram = "mtree";
  };
}
