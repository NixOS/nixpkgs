{ mkDerivation }:
mkDerivation {
  path = "bin/rm";

  meta = {
    description = "Remove files and directories";
    mainProgram = "rm";
  };
}
