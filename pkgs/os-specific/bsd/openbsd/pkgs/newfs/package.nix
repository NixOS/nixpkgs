{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/newfs";
  extraPaths = [
    "sbin/mount"
    "sbin/disklabel"
  ];

  meta = {
    description = "Create a Fast File System";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
      ];
    mainProgram = "newfs";
  };
}
