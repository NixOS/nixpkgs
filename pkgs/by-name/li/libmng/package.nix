{
  lib,
  stdenv,
  fetchurl,
  zlib,
  libpng,
  libjpeg,
  lcms2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmng";
  version = "2.0.3";

  src = fetchurl {
    url = "mirror://sourceforge/libmng/libmng-${finalAttrs.version}.tar.xz";
    hash = "sha256-SkYv3UjUvILB16IRBsihi2L4zABCRUMjBY5toNu1fdM=";
  };

  outputs = [
    "out"
    "dev"
    "devdoc"
  ];
  outputMan = "devdoc";

  propagatedBuildInputs = [
    zlib
    libpng
    libjpeg
    lcms2
  ];

  meta = {
    description = "Reference library for reading, displaying, writing and examining Multiple-Image Network Graphics";
    homepage = "https://sourceforge.net/projects/libmng/";
    license = lib.licenses.zlib;
    maintainers = [ ];
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };
})
