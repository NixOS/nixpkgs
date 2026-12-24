{
  lib,
  stdenv,
  fetchurl,
  exampleSupport ? false, # Example encoding program
  fetchpatch,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fdk-aac";
  version = "3.0.0";

  src = fetchurl {
    url = "mirror://sourceforge/opencore-amr/fdk-aac/fdk-aac-${finalAttrs.version}.tar.gz";
    hash = "sha256-cLlYV7lY+495RIkweoeEXd5MwfzqBg8/KfQOSy/hbII=";
  };

  # backport i686 build fix
  patches = lib.optionals stdenv.hostPlatform.isi686 [
    (fetchpatch {
      url = "https://github.com/mstorsjo/fdk-aac/commit/c41c3c7516ea8d0d78a53b96b30bed3a29745cc6.diff";
      hash = "sha256-x5cVaXCiUjugHWZO5fZlX2frEuqIfLCuxB0ildlSub8=";
    })
  ];

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;

  enableParallelBuilding = true;

  configureFlags = lib.optional exampleSupport "--enable-example";

  __structuredAttrs = true;

  meta = {
    description = "High-quality implementation of the AAC codec from Android";
    homepage = "https://sourceforge.net/projects/opencore-amr/";
    license = lib.licenses.fraunhofer-fdk;
    maintainers = [ lib.maintainers.jopejoe1 ];
    platforms = lib.platforms.all;
  };
})
