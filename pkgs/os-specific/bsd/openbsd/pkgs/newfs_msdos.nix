{ mkDerivation }:

mkDerivation {
  path = "sbin/newfs_msdos";

  meta = {
    description = "Create a FAT file system";
    mainProgram = "newfs_msdos";
  };
}
