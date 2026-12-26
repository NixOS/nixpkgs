{ lib, mkDerivation }:
mkDerivation {
  path = "bin/ps";

  meta = {
    description = "Display process status";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "ps";
  };
}
