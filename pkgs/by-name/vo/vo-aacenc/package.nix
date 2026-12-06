{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vo-aacenc";
  version = "0.1.3";

  src = fetchurl {
    url = "mirror://sourceforge/opencore-amr/fdk-aac/vo-aacenc-${finalAttrs.version}.tar.gz";
    hash = "sha256-5Rp0d6NZ8Y33xPgtGV2rThTnQUy9SM95zBlfxEaFDzY=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "VisualOn AAC encoder library";
    homepage = "https://sourceforge.net/projects/opencore-amr/";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.baloo ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "vo-aacenc" ];
  };
})
