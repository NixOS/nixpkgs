{ mkDerivation }:
mkDerivation {
  path = "usr.bin/login";

  meta = {
    description = "Start a user session";
    mainProgram = "login";
  };
}
