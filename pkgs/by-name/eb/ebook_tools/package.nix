{
  lib,
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  libxml2,
  libzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ebook-tools";
  version = "0.2.3";

  src = fetchurl {
    url = "mirror://kde/stable/ebook-tools/ebook-tools-${finalAttrs.version}.tar.xz";
    hash = "sha256-SIRkth2HkONr1E+6B8F8KoMXhSAwk0W43oMQin7EtL8=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    libxml2
    libzip
  ];

  meta = {
    homepage = "http://ebook-tools.sourceforge.net";
    description = "Tools and library for dealing with various ebook file formats";
    maintainers = [ ];
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
  };
})
