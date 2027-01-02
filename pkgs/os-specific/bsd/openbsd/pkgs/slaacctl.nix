{ lib, mkDerivation }:
mkDerivation {
  path = "usr.sbin/slaacctl";

  extraPaths = [ "sbin/slaacd" ];

  meta = {
    description = "Control IPv6 stateless address autoconfiguration";
    license = lib.licenses.isc;
    mainProgram = "slaacctl";
  };
}
