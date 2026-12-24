{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  libtool,
  pkg-config,
  asciidoc,
  libxslt,
  libxml2,
  docbook_xml_dtd_45,
  docbook-xsl-nons,
  libarchive,
  xz,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pixz";
  version = "1.0.7";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    autoconf
    automake
    asciidoc
  ];
  buildInputs = [
    libtool
    libxslt
    libxml2
    docbook_xml_dtd_45
    docbook-xsl-nons
    libarchive
    xz
  ];
  preBuild = ''
    echo "XML_CATALOG_FILES='$XML_CATALOG_FILES'"
  '';
  src = fetchFromGitHub {
    owner = "vasi";
    repo = "pixz";
    rev = "v${finalAttrs.version}";
    sha256 = "163axxs22w7pghr786hda22mnlpvmi50hzhfr9axwyyjl9n41qs2";
  };
  preConfigure = ''
    ./autogen.sh
  '';

  meta = {
    description = "Parallel compressor/decompressor for xz format";
    homepage = "https://github.com/vasi/pixz";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.raskin ];
    platforms = lib.platforms.unix;
    mainProgram = "pixz";
  };
})
