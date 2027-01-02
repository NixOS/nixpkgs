{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/fsck_msdos";
  extraPaths = [ "sbin/fsck" ];

  meta = {
    description = "Check and repair FAT file systems";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3 # fsutil.c from fsck
      ];
    mainProgram = "fsck_msdos";
  };
}
