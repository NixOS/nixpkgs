{ mkDerivation }:
mkDerivation {
  path = "bin/cp";

  meta = {
    description = "Copy files and directories";
    mainProgram = "cp";
  };
}
