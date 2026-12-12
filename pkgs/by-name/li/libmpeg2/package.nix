{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.5.1";
  pname = "libmpeg2";

  src = fetchurl {
    url = "http://libmpeg2.sourceforge.net/files/libmpeg2-${finalAttrs.version}.tar.gz";
    hash = "sha256-3uIuiTy1/Csrbr1guIR4q4VWyzuT+aDXzo87YYUYcdQ=";
  };

  patches = [
    # Fixes mismatching definitions with C23 / GCC15 on non-glibc platforms
    ./getopt-getenv-signatures.patch
  ];

  # Otherwise clang fails with 'duplicate symbol ___sputc'
  buildFlags = lib.optional stdenv.hostPlatform.isDarwin "CFLAGS=-std=gnu89";

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    homepage = "http://libmpeg2.sourceforge.net/";
    description = "Free library for decoding mpeg-2 and mpeg-1 video streams";
    license = lib.licenses.gpl2;
    maintainers = [ ];
    pkgConfigModules = [
      "libmpeg2"
      "libmpeg2convert"
    ];
    platforms = with lib.platforms; unix;
  };
})
