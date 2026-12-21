{
  lib,
  mkDerivation,
  compat,
}:
mkDerivation {
  path = "usr.bin/ctags";

  buildInputs = [ compat ];

  meta = {
    description = "Generate source code tags for the OpenBSD build";
    license = lib.licenses.bsd3;
    mainProgram = "ctags";
    platforms = lib.platforms.linux;
  };
}
