{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/mknod";

  meta = {
    description = "Create device files and named pipes";
    license =
      with lib.licenses;
      AND [
        bsd3 # mknod.8
        isc
      ];
    mainProgram = "mknod";
  };
}
