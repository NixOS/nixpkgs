{
  lib,
  mkDerivation,
  compat,
}:
mkDerivation {
  path = "usr.bin/ctags";

  buildInputs = [ compat ];

  meta.platforms = lib.platforms.linux;
}
