{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/mount_msdos";
  extraPaths = [
    "sbin/mount"
  ];

  meta = {
    description = "Mount a FAT file system";
    license =
      with lib.licenses;
      AND [
        bsd3 # getmntopts.c from mount
        bsdOriginal
      ];
    mainProgram = "mount_msdos";
  };
}
