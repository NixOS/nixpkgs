{
  lib,
  stdenv,
  fetchurl,
  libwpg,
  libwpd,
  lcms2,
  pkg-config,
  librevenge,
  icu,
  boost,
  cppunit,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcdr";
  version = "0.1.11";

  src = fetchurl {
    url = "https://dev-www.libreoffice.org/src/libcdr-${finalAttrs.version}.tar.xz";
    hash = "sha256-Y5Q8l3feq3xny4LRF+fWj3EiOUab7fBT4brqlv1ISy0=";
  };

  strictDeps = true;

  buildInputs = [
    libwpg
    libwpd
    lcms2
    librevenge
    icu
    boost
    cppunit
    zlib
  ];

  nativeBuildInputs = [ pkg-config ];

  enableParallelBuilding = true;

  meta = {
    description = "Library providing ability to interpret and import Corel Draw drawings into various applications";
    homepage = "https://wiki.documentfoundation.org/DLP/Libraries/libcdr";
    platforms = lib.platforms.all;
    license = lib.licenses.mpl20;
  };
})
