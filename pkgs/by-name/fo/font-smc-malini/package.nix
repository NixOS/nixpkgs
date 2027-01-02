{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "font-smc-malini";
  version = "20241013";

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchzip {
    url = "https://smc.org.in/downloads/fonts/malini/Malini.zip";
    hash = "sha256-0VMT2eG6taucozu4PbHpooGg3m6k8fw9IClTj+t4Z+c=";
    stripRoot = false;
  };

  dontBuild = true;

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Malini is a variable typeface designed for reading long-form Malayalam text set at body sizes, where clarity and typographic color matter most. Designed by Santhosh Thottingal. Maintained by SMC";
    homepage = "https://smc.org.in/fonts/malini";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ aashiks ];
  };
})
