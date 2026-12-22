{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  yasm,
  freetype,
  fribidi,
  harfbuzz,
  libunibreak,
  libunibreakSupport ? true, # Ensure proper Unicode/CJK line-breaking support
  fontconfigSupport ? true,
  fontconfig ? null, # fontconfig support
  largeTilesSupport ? false, # Use larger tiles in the rasterizer
  libiconv,
  testers,
}:

assert fontconfigSupport -> fontconfig != null;

stdenv.mkDerivation (finalAttrs: {
  pname = "libass";
  version = "0.17.5";

  src = fetchurl {
    url = "https://github.com/libass/libass/releases/download/${finalAttrs.version}/libass-${finalAttrs.version}.tar.xz";
    hash = "sha256-LcolwODIN93wC1IBGz+CysHk3dOtAYIngGsMIoiGSsw=";
  };

  outputs = [
    "out"
    "dev"
  ];

  configureFlags = [
    (lib.enableFeature libunibreakSupport "libunibreak")
    (lib.enableFeature fontconfigSupport "fontconfig")
    (lib.enableFeature largeTilesSupport "large-tiles")
  ];

  nativeBuildInputs = [
    pkg-config
    yasm
  ];

  buildInputs = [
    freetype
    fribidi
    harfbuzz
  ]
  ++ lib.optional libunibreakSupport libunibreak
  ++ lib.optional fontconfigSupport fontconfig;

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Portable ASS/SSA subtitle renderer";
    homepage = "https://github.com/libass/libass";
    license = lib.licenses.isc;
    platforms = lib.platforms.unix;
    maintainers = [ ];
    pkgConfigModules = [ "libass" ];
  };
})
