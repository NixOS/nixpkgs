{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/ktrace";

  meta = {
    description = "Enable kernel process tracing";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        isc
      ];
    mainProgram = "ktrace";
  };
}
