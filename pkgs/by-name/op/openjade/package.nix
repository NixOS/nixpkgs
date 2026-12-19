{
  lib,
  stdenv,
  fetchurl,
  opensp,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openjade";
  version = "1.3.2";

  src = fetchurl {
    url = "mirror://sourceforge/openjade/openjade-${finalAttrs.version}.tar.gz";
    sha256 = "1l92sfvx1f0wmkbvzv1385y1gb3hh010xksi1iyviyclrjb7jb8x";
  };

  patches = [ ./msggen.patch ];

  # Fix "Collector::~Collector(): Assertion `p->hasFinalizer_' failed" abort
  # when processing DocBook DSSSL stylesheets with modern compilers.
  env.NIX_CFLAGS_COMPILE = "-O0";

  buildInputs = [
    opensp
    perl
  ];

  __structuredAttrs = true;

  strictDepes = true;

  configureFlags = [
    "--enable-spincludedir=${opensp}/include/OpenSP"
    "--enable-splibdir=${opensp}/lib"
  ];

  # Install DSSSL catalog/DTDs so openjade can resolve DSSSL stylesheet declarations
  # (e.g. -//James Clark//DTD DSSSL Style Sheet//EN).
  postInstall = ''
    install -Dm644 -t $out/share/sgml/openjade \
      dsssl/catalog dsssl/*.dtd dsssl/*.dsl
  '';

  meta = {
    description = "Implementation of DSSSL, an ISO standard for formatting SGML (and XML) documents";
    mainProgram = "openjade";
    maintainers = with lib.maintainers; [ guelakais ];
    license = lib.licenses.mit;
    homepage = "https://openjade.sourceforge.net/";
    platforms = lib.platforms.linux;
  };
})
