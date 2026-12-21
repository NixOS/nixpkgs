{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/ifconfig";

  meta = {
    description = "Configure network interfaces";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        isc
      ];
    mainProgram = "ifconfig";
  };
}
