{
  mkDerivation,
  libcMinimal,
  bsdSetupHook,
  openbsdSetupHook,
  makeMinimal,
  byacc,
  install,
  tsort,
  lorder,
  mandoc,
  statHook,
}:

mkDerivation {
  path = "lib/libutil";

  libcMinimal = true;

  outputs = [
    "out"
    "man"
  ];

  nativeBuildInputs = [
    bsdSetupHook
    openbsdSetupHook
    makeMinimal
    byacc
    install
    tsort
    lorder
    mandoc
    statHook
  ];

  meta = {
    description = "System utility library for OpenBSD";
  };
}
