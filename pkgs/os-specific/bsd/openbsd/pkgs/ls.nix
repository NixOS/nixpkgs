{ lib, mkDerivation }:
mkDerivation {
  path = "bin/ls";

  meta = {
    description = "List directory contents";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
        publicDomain # main.c
      ];
    mainProgram = "ls";
  };
}
