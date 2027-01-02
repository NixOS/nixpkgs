{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/umount";

  meta = {
    description = "Unmount file systems";
    license = lib.licenses.bsd3;
    mainProgram = "umount";
  };
}
