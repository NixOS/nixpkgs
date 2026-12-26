{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/fsck_ffs";
  extraPaths = [
    "sbin/fsck"
    "sys/ufs/ffs"
  ];

  meta = {
    description = "Check and repair Fast File Systems";
    license =
      with lib.licenses;
      AND [
        bsd3
        free # extern.h has a nonstandard BSD notice
      ];
    mainProgram = "fsck_ffs";
  };
}
