{ mkDerivation }:
mkDerivation {
  path = "bin/stty";

  meta = {
    description = "Display or change terminal settings";
    mainProgram = "stty";
  };
}
