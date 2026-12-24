{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  installFonts,
  openmono,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono-kinky";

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
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoKinky-${finalAttrs.version}.zip";
    hash = "sha256-OdCqTxsx7xfUetr6laDHYAVgWH7rgzrfztL78kV4xCU=";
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
