{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/sysctl";
  patches = [ ./no-perms.patch ];

  meta = {
    description = "Get or set kernel parameters";
    license = lib.licenses.bsd3;
    mainProgram = "sysctl";
  };
}
