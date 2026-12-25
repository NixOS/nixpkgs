{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "font-smc-chilanka";
  version = "20241013";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://smc.org.in/downloads/fonts/chilanka/chilanka.zip";
    hash = "sha256-z+pRvm/8alA3TbUBuR4oDD/kpvuXJTqOBlzXEKBZvnE=";
    stripRoot = false;
  };

  dontBuild = true;

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Chilanka is a Malayalam handwriting style font designed by Santhosh Thottingal";
    homepage = "https://smc.org.in/fonts/chilanka";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ aashiks ];
  };
})
