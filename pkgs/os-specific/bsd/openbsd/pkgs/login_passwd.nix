{ mkDerivation }:
mkDerivation {
  path = "libexec/login_passwd";

  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "Password authentication for OpenBSD";
    mainProgram = "login_passwd";
  };
}
