{
  stdenvNoCC,
  fetchzip,
  moralerspace,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "moralerspace-jpdoc";
  inherit (moralerspace) version meta;

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://github.com/yuru7/moralerspace/releases/download/v${finalAttrs.version}/MoralerspaceJPDOC_v${finalAttrs.version}.zip";
    hash = "sha256-FDiWiqIAFoiA1SFCv7ff5kCfPcKTbSxxGBWHOljQYVg=";
  };

  nativeBuildInputs = [ installFonts ];

  passthru = {
    inherit (moralerspace) updateScript;
  };
})
