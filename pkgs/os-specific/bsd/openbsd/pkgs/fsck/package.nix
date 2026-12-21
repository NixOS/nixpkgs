{ mkDerivation }:
mkDerivation {
  path = "sbin/fsck";

  patches = [ ./fsck-path.patch ];

  meta = {
    description = "Check and repair file systems";
    mainProgram = "fsck";
  };
}
