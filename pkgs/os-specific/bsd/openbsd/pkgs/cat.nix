{ mkDerivation }:
mkDerivation {
  path = "bin/cat";

  meta = {
    description = "Concatenate and print files";
    mainProgram = "cat";
  };
}
