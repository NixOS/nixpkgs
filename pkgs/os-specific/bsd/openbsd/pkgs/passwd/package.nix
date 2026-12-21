{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/passwd";
  extraPaths = [ "usr.bin/chpass" ];

  # The system supplies the setuid wrapper.
  makeFlags = [ "BINMODE=0555" ];

  meta = {
    description = "OpenBSD password-changing utility";
    license =
      with lib.licenses;
      AND [
        bsd3
        bsdOriginal # pwd_check.c
      ];
    mainProgram = "passwd";
  };
}
