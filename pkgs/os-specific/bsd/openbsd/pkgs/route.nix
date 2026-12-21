{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/route";

  meta = {
    description = "Display and modify routing tables";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "route";
  };
}
