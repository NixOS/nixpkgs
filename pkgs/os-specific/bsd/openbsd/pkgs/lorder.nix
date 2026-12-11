{
  lib,
  bashNonInteractive,
  mkDerivation,
  bsdSetupHook,
  openbsdSetupHook,
  makeMinimal,
  install,
}:

mkDerivation {
  noCC = true;
  path = "usr.bin/lorder";
  nativeBuildInputs = [
    bsdSetupHook
    openbsdSetupHook
    makeMinimal
    install
  ];

  buildInputs = [ bashNonInteractive ]; # Shebang of bin/lorder

  meta.platforms = lib.platforms.unix;
}
