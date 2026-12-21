{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/reboot";

  meta = {
    description = "Stop or restart the system";
    license = lib.licenses.bsd3;
    mainProgram = "reboot";
  };
}
