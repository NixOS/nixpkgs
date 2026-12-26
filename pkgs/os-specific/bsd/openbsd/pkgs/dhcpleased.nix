{
  lib,
  mkDerivation,
  libevent,
  byacc,
}:
mkDerivation {
  path = "sbin/dhcpleased";

  buildInputs = [ libevent ];
  extraNativeBuildInputs = [ byacc ];

  meta = {
    description = "DHCP client for OpenBSD";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "dhcpleased";
  };
}
