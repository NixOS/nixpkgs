{
  lib,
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
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        bsdOriginal # check_expire.c
        isc
        tcpWrappers # login_fbtab.c and login_fbtab.3
      ];
  };
}
