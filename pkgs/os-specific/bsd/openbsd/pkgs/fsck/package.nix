{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/fsck";

  patches = [ ./fsck-path.patch ];

  meta = {
    description = "Check and repair file systems";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
      ];
    mainProgram = "fsck";
  };
}
