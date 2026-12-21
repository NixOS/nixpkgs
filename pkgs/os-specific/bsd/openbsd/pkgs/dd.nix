{ mkDerivation }:
mkDerivation {
  path = "bin/dd";

  meta = {
    description = "Convert and copy a file";
    mainProgram = "dd";
  };
}
