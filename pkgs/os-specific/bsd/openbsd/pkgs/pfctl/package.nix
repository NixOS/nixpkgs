{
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
    mainProgram = "pfctl";
  };
}
