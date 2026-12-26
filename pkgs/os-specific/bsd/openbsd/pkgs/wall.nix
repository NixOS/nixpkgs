{ mkDerivation }:
mkDerivation {
  path = "usr.bin/wall";

  makeFlags = [ "BINMODE=0555" ];
}
