{ mkDerivation }:
mkDerivation {
  path = "bin/ps";

  meta = {
    description = "Display process status";
    mainProgram = "ps";
  };
}
