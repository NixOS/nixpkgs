{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "uzura-font";
  version = "1.00";

  src = fetchzip {
    url = "https://azukifont.com/font/uzurafont${
      lib.replaceStrings [ "." ] [ "" ] finalAttrs.version
    }.zip";
    stripRoot = false;
    hash = "sha256-LWsK8dviTylgj/suv4YCagJhMn5IMJw0un6w5yvgL68=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Rounded handwriting-style Japanese font";
    homepage = "https://azukifont.com/font/uzura.html";
    # Free to use, but redistribution and modification are prohibited:
    # https://azukifont.com/kiyaku.html
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ rezadoz ];
  };
})
