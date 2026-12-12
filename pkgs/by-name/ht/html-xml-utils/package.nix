{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  curl,
  gperf,
  libiconv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "html-xml-utils";
  version = "8.7";

  src = fetchurl {
    url = "https://www.w3.org/Tools/HTML-XML-utils/html-xml-utils-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-iIoxYxp6cDCLsvMz4HfQQW9Lt4MX+Gl/+0qVGH9ncwE=";
  };

  patches = [ ./gcc15.patch ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ gperf ];

  buildInputs = [
    bashNonInteractive # Shebang of hxcite-mkbib
    curl
    libiconv
  ];

  meta = {
    description = "Utilities for manipulating HTML and XML files";
    homepage = "https://www.w3.org/Tools/HTML-XML-utils/";
    license = lib.licenses.w3c;
    platforms = lib.platforms.all;
  };
})
