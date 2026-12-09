# GHC 7.8.4 built by GHC 7.4.2: registerised with the native code generator,
# statically linked, without GHCi or profiling (build.mk).  The last GHC of
# the chain on GMP 6.1.2.  The tarball's generated parsers and lexers are used
# as shipped.
{
  mkGhc,
  ncurses,
  gmp,
  ghc742,
}:

mkGhc {
  version = "7.8.4";
  hash = "sha256-wxnNlK2yhBd+0ObSFUbtC5AK2EuGuHwGqZ6sNRUpgsQ=";
  srcExtension = "xz";
  boot = ghc742;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu89 -fpermissive -w";

  buildInputs = [
    gmp
    ncurses
  ];
}
