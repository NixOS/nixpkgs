# GHC 6.6 built by GHC 6.2.2: unregisterised via C, without GHCi, the native
# code generator or profiling.
#
# The chain's patch lets configure accept a current Perl, passes -threaded
# only with GHCi, gives the rts package's C options -std=gnu89 -fwrapv, and
# adds a mk/build.mk with the configuration and the C flags a 2006 tree needs
# from a current gcc.  The tarball's generated parsers and lexers are newer
# than their grammars and are used as shipped, as for GHC 6.2.2, so neither
# happy nor alex is needed.
{
  mkGhc,
  ghc-bootstrap-src,
  gmp,
  ghc622,
}:

mkGhc {
  version = "6.6";
  hash = "sha256-ebKikTbVbIEgpSYYgpdgMwTcgNMJPNp2/ek5331NzH4=";
  boot = ghc622;
  configureCFlags = "-std=gnu89 -fpermissive -w";

  patches = [
    "${ghc-bootstrap-src}/ghc66/ghc-6.6-by-622.patch"
    ./fptools-make-errors.patch
  ];

  buildInputs = [ gmp ];
}
