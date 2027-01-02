{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "garamond-libre";
  version = "1.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://github.com/dbenjaminmiller/garamond-libre/releases/download/${finalAttrs.version}/garamond-libre_${finalAttrs.version}.zip";
    stripRoot = false;
    hash = "sha256-cD/JMICtb6MPIUcWs2VOTHnb/05ma0/KKtPyR4oJlIc=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    homepage = "https://github.com/dbenjaminmiller/garamond-libre";
    description = "Garamond Libre font family";
    maintainers = [ ];
    license = lib.licenses.x11;
    platforms = lib.platforms.all;
  };
})
