{ mkDerivation }:

mkDerivation {
  path = "sbin/mount_tmpfs";
  extraPaths = [ "sbin/mount" ];

  meta = {
    description = "Mount a memory file system";
    mainProgram = "mount_tmpfs";
  };
}
