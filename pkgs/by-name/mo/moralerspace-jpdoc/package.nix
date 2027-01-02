{
  stdenvNoCC,
  fetchzip,
  moralerspace,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "moralerspace-jpdoc";
  inherit (moralerspace) version;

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

  meta = {
    description = "Composite font of Monaspace and IBM Plex Sans JP, with full-width symbols for Japanese documents";
    inherit (moralerspace.meta)
      homepage
      changelog
      license
      maintainers
      platforms
      ;
  };
})
