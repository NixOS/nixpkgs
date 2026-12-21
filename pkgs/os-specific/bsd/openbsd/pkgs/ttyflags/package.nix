{ mkDerivation }:
mkDerivation {
  path = "sbin/ttyflags";

  meta = {
    description = "Set device-specific flags for terminals";
    mainProgram = "ttyflags";
  };
}
