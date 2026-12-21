{ mkDerivation }:
mkDerivation {
  path = "bin/df";

  meta = {
    description = "Display free disk space";
    mainProgram = "df";
  };
}
