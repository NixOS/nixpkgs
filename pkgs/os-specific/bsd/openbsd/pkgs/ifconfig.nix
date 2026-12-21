{ mkDerivation }:
mkDerivation {
  path = "sbin/ifconfig";

  meta = {
    description = "Configure network interfaces";
    mainProgram = "ifconfig";
  };
}
