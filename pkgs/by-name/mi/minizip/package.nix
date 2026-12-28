{
  lib,
  stdenv,
  zlib,
  autoreconfHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "minizip";
  inherit (zlib) src version;

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [ zlib ];

  strictDeps = true;

  sourceRoot = "zlib-${zlib.version}/contrib/minizip";

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    description = "Compression library implementing the deflate compression method found in gzip and PKZIP";
    inherit (zlib.meta) license homepage;
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "minizip" ];
  };
})
