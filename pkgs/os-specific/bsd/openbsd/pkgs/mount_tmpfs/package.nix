{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/mount_tmpfs";
  extraPaths = [ "sbin/mount" ];

  meta = {
    description = "Mount a memory file system";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3 # getmntopts.c from mount
      ];
    mainProgram = "mount_tmpfs";
  };
}
