{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:

stdenvNoCC.mkDerivation {
  pname = "luculent";
  version = "2.0.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "http://www.eastfarthing.com/luculent/luculent.tar.xz";
    hash = "sha256-6NxLnTBnvHmTUTFa2wW0AuKPEbCqzaWQyiFVnF0sBqU=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Luculent font";
    homepage = "http://www.eastfarthing.com/luculent/";
    license = lib.licenses.ofl;
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
}
