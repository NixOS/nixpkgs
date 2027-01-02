{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libasyncns";
  version = "0.8";

  src = fetchurl {
    url = "https://0pointer.de/lennart/projects/libasyncns/libasyncns-${finalAttrs.version}.tar.gz";
    hash = "sha256-Txpm50bL5U/zwvutpYQ99Pu750gdgL4APo0RFhk1q3Q=";
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace libasyncns/asyncns.c \
      --replace-fail '<arpa/nameser.h>' '<arpa/nameser_compat.h>'
  '';

  configureFlags = lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    "ac_cv_func_malloc_0_nonnull=yes"
    "ac_cv_func_realloc_0_nonnull=yes"
  ];

  strictDeps = true;

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "http://0pointer.de/lennart/projects/libasyncns/";
    description = "C library for Linux/Unix for executing name service queries asynchronously";
    license = lib.licenses.lgpl21;
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libasyncns" ];
  };
})
