{ mkDerivation }:

mkDerivation {
  path = "sbin/mount_ffs";
  extraPaths = [ "sbin/mount" ];

  meta = {
    description = "Mount a Berkeley Fast File System";
    mainProgram = "mount_ffs";
  };
}
