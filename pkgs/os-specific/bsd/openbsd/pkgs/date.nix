{ mkDerivation }:
mkDerivation {
  path = "bin/date";

  meta = {
    description = "Display or set the system clock";
    mainProgram = "date";
  };
}
