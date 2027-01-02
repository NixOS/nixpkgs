{
  lib,
  stdenv,
  autoreconfHook,
  pkg-config,
  fetchurl,
  expat,
  openssl,
  libxml2,
  libxslt,
  curl,
  docbook-xsl-nons,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libdatovka";
  version = "0.7.2";

  src = fetchurl {
    url = "https://gitlab.nic.cz/datovka/libdatovka/-/archive/v${finalAttrs.version}/libdatovka-v${finalAttrs.version}.tar.gz";
    hash = "sha256-pct+COy7ibyNtwB8l/vDnEHBUEihlo5OaoXWXVRJBrQ=";
  };

  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  configureFlags = [
    "--with-docbook-xsl-stylesheets=${docbook-xsl-nons}/xml/xsl/docbook"
    "--enable-openssl-backend"
  ];

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    curl # for curl-config
    libxml2 # for xml2-config
    libxslt # for xsltproc
  ];
  buildInputs = [
    expat
    openssl
    libxml2
    curl
    docbook-xsl-nons
  ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Client library for accessing SOAP services of Czech government-provided Databox information system";
    homepage = "https://gitlab.nic.cz/datovka/libdatovka";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.ovlach ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [ "libdatovka" ];
  };
})
