# GHC 6.10.4 built by GHC 6.6: unregisterised via C, without GHCi, the native
# code generator or profiling (build.mk).  6.10.4 is the newest release whose
# configure accepts GHC 6.6 as the bootstrapping compiler.  The tarball's
# generated parsers and lexers are used as shipped.
{
  mkGhc,
  ncurses,
  gmp,
  ghc66,
}:

mkGhc {
  version = "6.10.4";
  hash = "sha256-1mqOUlcvT/gZ/lxONMbdHoSndj4lw/rcwiJFPAvYU00=";
  boot = ghc66;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu89 -fpermissive -w";

  patches = [
    ./fptools-make-errors.patch
    ./libffi-ar.patch
  ];

  # ncurses for the terminfo library
  buildInputs = [
    gmp
    ncurses
  ];
}
