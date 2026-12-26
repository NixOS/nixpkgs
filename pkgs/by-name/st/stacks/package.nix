{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stacks";
  version = "2.68";
  src = fetchurl {
    url = "https://catchenlab.life.illinois.edu/stacks/source/stacks-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-ncUeo1bWDrRVewstGohUqvrkkq7Yf5dOAknMCapedlA=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebangs of the stacks-* bash scripts
    zlib
  ];

  meta = {
    description = "Software pipeline for building loci from short-read sequences";
    homepage = "http://catchenlab.life.illinois.edu/stacks/";
    maintainers = [ lib.maintainers.bzizou ];
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
})
