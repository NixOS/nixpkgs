{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "font-smc-karumbi";
  version = "20241013";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://smc.org.in/downloads/fonts/karumbi/karumbi.zip";
    hash = "sha256-aeKH7CWbJNtkgv1PsaWWxyBZor+UO9q9Cctpc/qnEQU=";
    stripRoot = false;
  };

  dontBuild = true;

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "The Karumbi opentype font is a Malayalam traditional script font designed by Kevin Siji";
    homepage = "https://smc.org.in/fonts/karumbi";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ aashiks ];
  };
})
