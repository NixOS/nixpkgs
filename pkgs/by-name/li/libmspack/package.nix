{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmspack";
  version = "0.12alpha";

  src = fetchurl {
    url = "https://www.cabextract.org.uk/libmspack/libmspack-${finalAttrs.version}.tar.gz";
    hash = "sha256-GDTRB5pujblUb6ldOh/Cz2dhJKimC73X8wsttOtK1oM=";
  };

  meta = {
    description = "De/compression library for various Microsoft formats";
    homepage = "https://www.cabextract.org.uk/libmspack";
    license = lib.licenses.lgpl2Only;
    platforms = lib.platforms.unix;
  };
})
