{ mkDerivation }:

mkDerivation {
  path = "sbin/newfs";
  extraPaths = [
    "sbin/mount"
    "sbin/disklabel"
  ];

  meta = {
    description = "Create a Fast File System";
    mainProgram = "newfs";
  };
}
