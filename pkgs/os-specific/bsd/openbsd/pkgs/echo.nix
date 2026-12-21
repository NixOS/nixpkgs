{ mkDerivation }:
mkDerivation {
  path = "bin/echo";

  meta = {
    description = "Write arguments to standard output";
    mainProgram = "echo";
  };
}
