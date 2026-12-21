{ mkDerivation }:
mkDerivation {
  path = "sbin/mknod";

  meta = {
    description = "Create device files and named pipes";
    mainProgram = "mknod";
  };
}
