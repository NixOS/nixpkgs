{ mkDerivation }:
mkDerivation {
  path = "sbin/fsck_ffs";
  extraPaths = [
    "sbin/fsck"
    "sys/ufs/ffs"
  ];

  meta = {
    description = "Check and repair Fast File Systems";
    mainProgram = "fsck_ffs";
  };
}
