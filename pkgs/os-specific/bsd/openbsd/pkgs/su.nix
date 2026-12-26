{ mkDerivation }:
mkDerivation {
  path = "usr.bin/su";

  makeFlags = [ "BINMODE=0555" ];

  meta.mainProgram = "su";
}
