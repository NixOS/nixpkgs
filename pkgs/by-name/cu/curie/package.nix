{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "curie";
  version = "1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/oppiliappan/curie/releases/download/v${finalAttrs.version}/curie-v${finalAttrs.version}.tar.gz";
    hash = "sha256-B89GNbOmm3lY/cRWQJEFu/5morCM/WrRQb/m6covbt8=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Upscaled version of scientifica";
    homepage = "https://github.com/oppiliappan/curie";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ moni ];
  };
})
