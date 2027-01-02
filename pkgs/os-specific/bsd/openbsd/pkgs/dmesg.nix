{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/dmesg";

  meta = {
    description = "Display the kernel message buffer";
    license = lib.licenses.bsd3;
    mainProgram = "dmesg";
  };
}
