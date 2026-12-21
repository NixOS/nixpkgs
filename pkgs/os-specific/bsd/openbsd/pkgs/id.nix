{ mkDerivation }:
mkDerivation {
  path = "usr.bin/id";

  meta = {
    description = "Display user and group identities";
    mainProgram = "id";
  };
}
