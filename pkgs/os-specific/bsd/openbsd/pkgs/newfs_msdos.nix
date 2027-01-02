{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/newfs_msdos";

  meta = {
    description = "Create a FAT file system";
    license = lib.licenses.bsd2;
    mainProgram = "newfs_msdos";
  };
}
