{ mkDerivation }:
mkDerivation {
  path = "sbin/dmesg";

  meta = {
    description = "Display the kernel message buffer";
    mainProgram = "dmesg";
  };
}
