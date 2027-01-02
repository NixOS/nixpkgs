{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/login";

  meta = {
    description = "Start a user session";
    license =
      with lib.licenses;
      AND [
        bsd3
        bsdOriginal
        isc
      ];
    mainProgram = "login";
  };
}
