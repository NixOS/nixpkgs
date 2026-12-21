{ mkDerivation }:
mkDerivation {
  path = "bin/ls";

  meta = {
    description = "List directory contents";
    mainProgram = "ls";
  };
}
