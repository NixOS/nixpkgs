{ lib, mkDerivation }:
mkDerivation {
  path = "libexec/login_passwd";

  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "Password authentication for OpenBSD";
    license =
      with lib.licenses;
      AND [
        bsdOriginal
        isc # login_passwd.8
      ];
    mainProgram = "login_passwd";
  };
}
