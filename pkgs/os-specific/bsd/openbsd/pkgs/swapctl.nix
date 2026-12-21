{ mkDerivation }:
mkDerivation {
  path = "sbin/swapctl";

  meta = {
    description = "Manage swap devices and files";
    mainProgram = "swapctl";
  };
}
