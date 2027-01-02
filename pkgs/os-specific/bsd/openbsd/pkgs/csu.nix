{
  lib,
  mkDerivation,
  fetchpatch,
  bsdSetupHook,
  openbsdSetupHook,
  makeMinimal,
  install,
  include,
}:

mkDerivation {
  noLibc = true;
  path = "lib/csu";
  patches = [
    # Support for a new NOBLIBSTATIC make variable
    (fetchpatch {
      name = "nolibstatic-support.patch";
      url = "https://marc.info/?l=openbsd-tech&m=171972639411562&q=raw";
      hash = "sha256-ZMegMq/A/SeFp8fofIyF0AA0IUo/11ZgKxg/UNT4z3E=";
      includes = [ "libexec/ld.so/*" ];
    })
  ];
  nativeBuildInputs = [
    bsdSetupHook
    openbsdSetupHook
    makeMinimal
    install
  ];
  buildInputs = [ include ];
  extraPaths = [ "libexec/ld.so" ];

  meta = {
    description = "C runtime startup objects for OpenBSD";
    license =
      with lib.licenses;
      AND [
        bsd2 # boot.h
        bsdOriginal # crt0.c and crtbegin.c
        isc # extern.h
      ];
  };
}
