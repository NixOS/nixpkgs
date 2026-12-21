{ mkDerivation }:
mkDerivation {
  path = "bin/hostname";

  meta = {
    description = "Display or set the host name";
    mainProgram = "hostname";
  };
}
