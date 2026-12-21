{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/mount_ffs";
  extraPaths = [ "sbin/mount" ];

  meta = {
    description = "Mount a Berkeley Fast File System";
    license = lib.licenses.bsd3;
    mainProgram = "mount_ffs";
  };
}
