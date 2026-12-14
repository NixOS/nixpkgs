{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  installFonts,
  openmono,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono-nerd";

  # openmono's updateScript also updates this version.
  # nixpkgs-update: no auto update
  inherit (openmono) version;

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoNerd-${finalAttrs.version}.zip";
    hash = "sha256-d+y+P6KSSFQ7Z5+KnbsWcHB0ND3+BvtCvSM/tdEVSeo=";
  };

  nativeBuildInputs = [
    unzip
    installFonts
  ];

  postInstall = ''
    install -Dm644 -t "$out/share/doc/${finalAttrs.pname}" OFL.txt NERD-FONTS.md
    cp -r licenses "$out/share/doc/${finalAttrs.pname}/licenses"
  '';

  meta = {
    description = "OpenMono font with single-cell Nerd Fonts icons for terminals";
    homepage = "https://github.com/anomalyco/openmono";
    changelog = "https://github.com/anomalyco/openmono/releases/tag/v${finalAttrs.version}";
    license =
      with lib.licenses;
      AND [
        ofl
        mit
        bitstreamVera
        cc-by-40
        unlicense
        asl20
      ];
    maintainers = [ lib.maintainers.r1w1s1 ];
    platforms = lib.platforms.all;
  };
})
