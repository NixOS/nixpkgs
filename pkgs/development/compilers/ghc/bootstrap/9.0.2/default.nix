# GHC 9.0.2 built by GHC 8.8.4, the last release with the make build system:
# registerised with the native code generator, GHCi and the threaded runtime
# system, statically linked, without profiling (build.mk).  The tarball's
# generated parsers and lexers are used as shipped.
{
  lib,
  mkGhc,
  ncurses,
  currentGmp,
  ghc884,
}:

mkGhc {
  version = "9.0.2";
  hash = "sha256-FA5CuWNGMi0aOesXYCvNx24pICitSmkoayMLqxiKkZc=";
  srcExtension = "xz";
  boot = ghc884;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu11 -w";

  # The tarball comes with a build of containers by the release's own GHC
  # (libraries/containers/containers/dist-install) and an object file in
  # utils/hsc2hs.  Nothing uses them.
  postUnpack = ''
    rm -r "$sourceRoot/libraries/containers/containers/dist-install"
    rm "$sourceRoot/utils/hsc2hs/test.o"
  '';

  # ghc-bignum records GMP's directories only when configure is given them,
  # and programs the installed compiler links need them outside this build
  configureFlags = [
    "--with-gmp-includes=${lib.getDev currentGmp}/include"
    "--with-gmp-libraries=${lib.getLib currentGmp}/lib"
  ];

  buildInputs = [
    currentGmp
    ncurses
  ];

  enableParallelBuilding = true;
}
