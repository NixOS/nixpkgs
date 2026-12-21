{
  lib,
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

  meta = {
    description = "List dependencies between object files";
    mainProgram = "lorder";
    platforms = lib.platforms.unix;
  };
}
