{
  lib,
  stdenv,
  autoreconfHook,
  ghostscript,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ijs";
  version = "0.35";

  # ijs is distributed inside the ghostscript source tree, but has its own version.
  inherit (ghostscript) src;

  postPatch = "cd ijs";

  enableParallelBuilding = true;

  nativeBuildInputs = [ autoreconfHook ];

  configureFlags = [ "--enable-shared" ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    homepage = "https://www.openprinting.org/download/ijs/";
    description = "Raster printer driver architecture";

    license = lib.licenses.gpl3Plus;

    platforms = lib.platforms.all;
    maintainers = [ ];
    pkgConfigModules = [ "ijs" ];
  };
})
