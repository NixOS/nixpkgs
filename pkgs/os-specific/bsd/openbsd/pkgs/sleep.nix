{ mkDerivation }:
mkDerivation {
  path = "bin/sleep";

  meta = {
    description = "Suspend execution for a specified interval";
    mainProgram = "sleep";
  };
}
