{ mkDerivation }:
mkDerivation {
  path = "sbin/mount_msdos";
  extraPaths = [
    "sbin/mount"
  ];

  meta = {
    description = "Mount a FAT file system";
    mainProgram = "mount_msdos";
  };
}
