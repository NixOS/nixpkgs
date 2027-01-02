{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vttest";
  version = "20261208";

  src = fetchurl {
    urls = [
      "https://invisible-mirror.net/archives/vttest/vttest-${finalAttrs.version}.tgz"
      "https://invisible-island.net/archives/vttest/vttest-${finalAttrs.version}.tgz"
    ];
    sha256 = "sha256-qYJBeo4nGr+Yl1D8yBW9sleM9EU5Fa7CUUG8bF8b/N4=";
  };

  meta = {
    description = "Tests the compatibility of so-called 'VT100-compatible' terminals";
    homepage = "https://invisible-island.net/vttest/";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "vttest";
  };
})
