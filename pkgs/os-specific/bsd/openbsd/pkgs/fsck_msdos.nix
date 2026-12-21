{ mkDerivation }:
mkDerivation {
  path = "sbin/fsck_msdos";
  extraPaths = [ "sbin/fsck" ];

  meta = {
    description = "Check and repair FAT file systems";
    mainProgram = "fsck_msdos";
  };
}
