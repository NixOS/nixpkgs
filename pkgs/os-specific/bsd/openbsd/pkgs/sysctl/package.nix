{ mkDerivation }:
mkDerivation {
  path = "sbin/sysctl";
  patches = [ ./no-perms.patch ];

  meta = {
    description = "Get or set kernel parameters";
    mainProgram = "sysctl";
  };
}
