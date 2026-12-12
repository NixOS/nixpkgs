{
  lib,
  stdenv,
  fetchurl,
  expat,
  gettext,
  gpgme,
  libgcrypt,
  libxml2,
  libxslt,
  curl,
  docbook_xsl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libisds";
  version = "0.11.2";

  src = fetchurl {
    url = "http://xpisar.wz.cz/libisds/dist/libisds-${finalAttrs.version}.tar.xz";
    sha256 = "sha256-YUb4N7J7EaYHHiFI965kUhtNitRTJfmY/ns3MTfkGPs=";
  };

  configureFlags = [
    "--with-docbook-xsl-stylesheets=${docbook_xsl}/xml/xsl/docbook"
    "--with-gpgme-prefix=${lib.getDev gpgme}"
    "--with-libcurl=${lib.getDev curl}"
    "--with-libgcrypt-prefix=${lib.getDev libgcrypt}"
    "XML2_CONFIG=${lib.getExe' (lib.getDev libxml2) "xml2-config"}"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gettext
    libxslt # xsltproc
  ];

  buildInputs = [
    expat
    gpgme
    libgcrypt
    libxml2
    curl
    docbook_xsl
  ];

  env.NIX_CFLAGS_COMPILE = toString [ "-Wno-error=deprecated-declarations" ];

  meta = {
    description = "Client library for accessing SOAP services of Czech government-provided Databox information system";
    homepage = "http://xpisar.wz.cz/libisds/";
    license = lib.licenses.lgpl3;
    maintainers = [ lib.maintainers.mmahut ];
    platforms = lib.platforms.linux;
  };
})
