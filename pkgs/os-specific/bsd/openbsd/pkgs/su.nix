{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/su";

  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "Run a shell as another user";
    license = lib.licenses.bsd3;
    mainProgram = "su";
  };
}
