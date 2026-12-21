{ mkDerivation }:
mkDerivation {
  path = "sbin/reboot";

  meta = {
    description = "Stop or restart the system";
    mainProgram = "reboot";
  };
}
