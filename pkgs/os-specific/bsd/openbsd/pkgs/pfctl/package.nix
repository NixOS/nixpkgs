{
  lib,
  mkDerivation,
  byacc,
}:
mkDerivation {
  path = "sbin/pfctl";
  extraPaths = [
    "sys/net"
  ];

  extraNativeBuildInputs = [
    byacc
  ];

  meta = {
    description = "Control the OpenBSD packet filter";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        isc
      ];
    mainProgram = "pfctl";
  };
}
