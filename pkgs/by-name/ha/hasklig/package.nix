{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "hasklig";
  version = "1.2";

  src = fetchzip {
    url = "https://github.com/i-tu/Hasklig/releases/download/v${finalAttrs.version}/Hasklig-${finalAttrs.version}.zip";
    stripRoot = false;
    hash = "sha256-FiOx9yKv0+B4DBT5tzkyoz4fXfJshV5eai3uG0oGi5Y=";
  };

  nativeBuildInputs = [ installFonts ];

  preInstall = ''
    rm -r __MACOSX
  '';

  meta = {
    changelog = "https://github.com/i-tu/Hasklig/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/i-tu/Hasklig";
    description = "Font with ligatures for Haskell code based off Source Code Pro";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      davidrusu
      pradyuman
    ];
  };
})
