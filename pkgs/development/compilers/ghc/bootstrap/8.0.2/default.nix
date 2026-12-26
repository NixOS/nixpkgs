# GHC 8.0.2 built by GHC 7.8.4: registerised with the native code generator,
# statically linked, without GHCi or profiling (build.mk).  The first GHC of
# the chain on the current GMP: from 8.0, integer-gmp works on limbs and does
# not meet GMP 6.2's lazy mpz_init.  The tarball's generated parsers and
# lexers are used as shipped.
{
  mkGhc,
  ncurses,
  currentGmp,
  ghc784,
}:

mkGhc {
  version = "8.0.2";
  hash = "sha256-EWJUU+HQaGs/pnOZiPcOysg2ytwwufDItJ75CR1hGLE=";
  srcExtension = "xz";
  boot = ghc784;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu11 -w";

  buildInputs = [
    currentGmp
    ncurses
  ];

  enableParallelBuilding = true;
}
