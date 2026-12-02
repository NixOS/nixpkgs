{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono-kinky";
  version = "1.001";

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoKinky-${finalAttrs.version}.zip";
    hash = "sha256-sFRHL2l3DaDcaHwc+PfP/v/1cCXcESNc/uNlclV4p5Y=";
  };

  nativeBuildInputs = [
    unzip
    installFonts
  ];

  postInstall = ''
    install -Dm644 OFL.txt "$out/share/doc/${finalAttrs.pname}/OFL.txt"
  '';

  meta = {
    description = "OpenMono font family with eleven alternate letter shapes";
    homepage = "https://github.com/anomalyco/openmono";
    changelog = "https://github.com/anomalyco/openmono/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.r1w1s1 ];
    platforms = lib.platforms.all;
  };
})
