{ mkDerivation }:
mkDerivation {
  path = "bin/kill";

  meta = {
    description = "Send signals to processes";
    mainProgram = "kill";
  };
}
