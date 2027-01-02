{
  lib,
  stdenv,
  fetchurl,
  expat,
  gpgme,
  libgcrypt,
  libxml2,
  libxslt,
  curl,
  docbook-xsl-nons,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libisds";
  version = "0.11.2";

  src = fetchurl {
    url = "http://xpisar.wz.cz/libisds/dist/libisds-${finalAttrs.version}.tar.xz";
    sha256 = "sha256-YUb4N7J7EaYHHiFI965kUhtNitRTJfmY/ns3MTfkGPs=";
  };

  configureFlags = [
    "--with-docbook-xsl-stylesheets=${docbook-xsl-nons}/xml/xsl/docbook"
  ];

  buildInputs = [
    expat
    gpgme
    libgcrypt
    libxml2
    libxslt
    curl
    docbook-xsl-nons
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
