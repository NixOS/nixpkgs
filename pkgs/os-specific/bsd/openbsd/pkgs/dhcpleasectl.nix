{ lib, mkDerivation }:
mkDerivation {
  path = "usr.sbin/dhcpleasectl";

  extraPaths = [ "sbin/dhcpleased" ];

  meta = {
    description = "Control the OpenBSD DHCP client";
    license = lib.licenses.isc;
    mainProgram = "dhcpleasectl";
  };
}
