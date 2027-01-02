{ lib, mkDerivation }:
mkDerivation {
  path = "sbin/ttyflags";

  meta = {
    description = "Set device-specific flags for terminals";
    license = lib.licenses.bsdOriginal;
    mainProgram = "ttyflags";
  };
}
