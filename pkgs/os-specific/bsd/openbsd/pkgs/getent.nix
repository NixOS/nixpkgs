{ mkDerivation }:
mkDerivation {
  path = "usr.bin/getent";

  meta = {
    description = "Look up entries in administrative databases";
    mainProgram = "getent";
  };
}
