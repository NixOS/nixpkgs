{ mkDerivation }:
mkDerivation {
  path = "libexec/login_passwd";

  makeFlags = [ "BINMODE=0555" ];
}
