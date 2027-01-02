{ lib, mkDerivation }:
mkDerivation {
  path = "bin/test";

  meta = {
    description = "Evaluate conditional expressions";
    license =
      with lib.licenses;
      AND [
        bsd3 # test.1
        publicDomain # test.c
      ];
    mainProgram = "test";
  };
}
