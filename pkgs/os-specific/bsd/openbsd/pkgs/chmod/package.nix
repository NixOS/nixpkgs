{ mkDerivation }:
mkDerivation {
  path = "bin/chmod";

  patches = [ ./no-sbin.patch ];

  meta = {
    description = "Change file modes, ownership and flags";
    mainProgram = "chmod";
  };
}
