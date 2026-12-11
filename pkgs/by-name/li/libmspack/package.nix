{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmspack";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.11alpha";

  src = fetchurl {
    url = "https://www.cabextract.org.uk/libmspack/libmspack-${finalAttrs.version}.tar.gz";
    hash = "sha256-cN0fsvCuzDZ5G3Gh4YQOYhcweeraoIEZLRwyOg7uohs=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.12alpha";

  src = fetchurl {
    url = "https://www.cabextract.org.uk/libmspack/libmspack-${finalAttrs.version}.tar.gz";
    hash = "sha256-GDTRB5pujblUb6ldOh/Cz2dhJKimC73X8wsttOtK1oM=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.11alpha";

  src = fetchurl {
    url = "https://www.cabextract.org.uk/libmspack/libmspack-${finalAttrs.version}.tar.gz";
    hash = "sha256-cN0fsvCuzDZ5G3Gh4YQOYhcweeraoIEZLRwyOg7uohs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "De/compression library for various Microsoft formats";
    homepage = "https://www.cabextract.org.uk/libmspack";
    license = lib.licenses.lgpl2Only;
    platforms = lib.platforms.unix;
  };
})
