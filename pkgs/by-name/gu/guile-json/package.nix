{
  lib,
  stdenv,
  fetchurl,
  guile,
  texinfo,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "guile-json";
  version = "4.8.0";

  src = fetchurl {
    url = "mirror://savannah/guile-json/guile-json-${finalAttrs.version}.tar.gz";
    hash = "sha256-nJGWiK/u0Mxl8WFE/Zrnur2CDq/lEMiQJZYALYT9GE0=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [
    guile
    pkg-config
    texinfo
  ];
  buildInputs = [
    guile
  ];
  doCheck = true;
  makeFlags = [ "GUILE_AUTO_COMPILE=0" ];

  guileImportsCheck = [
    "json"
  ];

  meta = {
    description = "JSON Bindings for GNU Guile";
    homepage = "https://savannah.nongnu.org/projects/guile-json";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ethancedwards8 ];
    platforms = lib.platforms.all;
  };
})
