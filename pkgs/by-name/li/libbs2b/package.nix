{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  libsndfile,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libbs2b";
  version = "3.1.0";

  src = fetchurl {
    url = "mirror://sourceforge/bs2b/libbs2b-${finalAttrs.version}.tar.bz2";
    hash = "sha256-R5mXS+ze7t8NsAEVvGP2DqP+SyXx39tpA1BYOacg5G8=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libsndfile ];

  strictDeps = true;

  configureFlags = [
    # Required for cross-compilation.
    # Prevents linking error with 'undefined reference to rpl_malloc'.
    # I think it's safe to assume that most libcs will properly handle
    # realloc(NULL, size) and treat it like malloc(size).
    "ac_cv_func_malloc_0_nonnull=yes"
  ];
  hardeningDisable = [ "format" ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    homepage = "https://bs2b.sourceforge.net/";
    description = "Bauer stereophonic-to-binaural DSP library";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libbs2b" ];
  };
})
