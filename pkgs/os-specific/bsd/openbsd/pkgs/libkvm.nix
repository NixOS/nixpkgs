{ lib, mkDerivation }:
mkDerivation {
  path = "lib/libkvm";

  libcMinimal = true;

  meta = {
    description = "Library for accessing kernel memory";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        isc
      ];
  };
}
