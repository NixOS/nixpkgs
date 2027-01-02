{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/wall";

  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "Write a message to logged-in users";
    license = lib.licenses.bsd3;
    mainProgram = "wall";
  };
}
