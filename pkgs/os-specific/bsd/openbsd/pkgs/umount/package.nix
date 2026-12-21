{ mkDerivation }:

mkDerivation {
  path = "sbin/umount";

  meta = {
    description = "Unmount file systems";
    mainProgram = "umount";
  };
}
