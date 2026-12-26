# GHC 7.4.2 built by GHC 6.12.3: registerised with the native code generator,
# without GHCi or profiling (build.mk).  7.4.2 asks for a 6.12 or later as the
# bootstrapping compiler, so 7.0 and 7.2 are skipped.  The tarball's
# generated parsers and lexers are used as shipped.
{
  mkGhc,
  ncurses,
  gmp,
  ghc6123,
}:

mkGhc {
  version = "7.4.2";
  hash = "sha256-8u4SiaM8xwU5KHEphBrMfq8WESu2DFm1pu6RiHv9g20=";
  boot = ghc6123;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu89 -fpermissive -w";

  # The tarball comes with utils/ghc-pwd/dist-boot, a ghc-pwd binary built by
  # the release's own GHC.  configure rebuilds it anyway.
  postUnpack = ''
    rm -r "$sourceRoot/utils/ghc-pwd/dist-boot"
  '';

  buildInputs = [
    gmp
    ncurses
  ];
}
