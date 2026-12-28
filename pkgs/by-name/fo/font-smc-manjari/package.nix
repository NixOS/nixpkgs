{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "font-smc-manjari";
  version = "20241013";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://smc.org.in/downloads/fonts/manjari/manjari.zip";
    hash = "sha256-Sq/7UOBO54c3id6FMZeOmnZTRceEkMAAN8W+C7v7Mtw=";
    stripRoot = false;
  };

  dontBuild = true;

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Multipurpose font for body and titles, following a spiral theme and curves of Malayalam";
    homepage = "https://smc.org.in/fonts/manjari";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ aashiks ];
  };
})
