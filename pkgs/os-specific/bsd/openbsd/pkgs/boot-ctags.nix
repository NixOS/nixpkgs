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
    mainProgram = "ctags";
    platforms = lib.platforms.linux;
  };
}
