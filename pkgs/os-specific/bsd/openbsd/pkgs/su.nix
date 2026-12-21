{ mkDerivation }:
mkDerivation {
  path = "usr.bin/su";

  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "Run a shell as another user";
    mainProgram = "su";
  };
}
