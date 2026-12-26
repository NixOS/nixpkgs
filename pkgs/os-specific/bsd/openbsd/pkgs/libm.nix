{ lib, mkDerivation }:

mkDerivation {
  path = "lib/libm";

  libcMinimal = true;

  outputs = [
    "out"
    "man"
  ];

  extraPaths = [ "sys" ];

  meta = {
    description = "Mathematical functions for the OpenBSD C library";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        bsdOriginal # e_exp.S
        isc
        publicDomain
        sunPro # fdlibm
      ];
  };
}
