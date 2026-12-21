{ mkDerivation }:
mkDerivation {
  path = "bin/ed";

  meta = {
    description = "Line-oriented text editor";
    mainProgram = "ed";
  };
}
