{ mkDerivation }:
mkDerivation {
  path = "bin/pwd";

  meta = {
    description = "Print the working directory";
    mainProgram = "pwd";
  };
}
