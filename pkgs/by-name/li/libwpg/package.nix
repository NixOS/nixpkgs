{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  libwpd,
  zlib,
  librevenge,
  boost,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libwpg";
  version = "0.3.5";

  src = fetchurl {
    url = "mirror://sourceforge/libwpg/libwpg-${finalAttrs.version}.tar.xz";
    hash = "sha256-yHeokEP9i3aD4W3rx49Tv2uwqJlVdawNnlnNE03kTds=";
  };

  buildInputs = [
    libwpd
    zlib
    librevenge
    boost
  ];
  nativeBuildInputs = [ pkg-config ];

  meta = {
    homepage = "https://libwpg.sourceforge.net";
    description = "C++ library to parse WPG";
    license = with lib.licenses; [
      lgpl21
      mpl20
    ];
    platforms = lib.platforms.all;
  };
})
