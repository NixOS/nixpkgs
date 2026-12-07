{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "kage";
  version = "1.0.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://gitlab.com/YKupriyanov/Kage/-/releases/v${finalAttrs.version}/downloads/Kage-macOS.zip";
    hash = "sha256-drC5Qn/2E4UyaLVv8koOXmy5k4ZSi673RruNGGgh0VY=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true; # Preserve upstream's notarized app bundle signature.

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    unzip -q "$src" -d "$out/Applications"

    runHook postInstall
  '';

  meta = {
    description = "Native macOS menu bar network stealth and telemetry shield";
    homepage = "https://gitlab.com/YKupriyanov/Kage";
    changelog = "https://gitlab.com/YKupriyanov/Kage/-/releases/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ YaroslavKupriyanov ];
    platforms = lib.platforms.darwin;
    mainDarwinApp = "Kage.app";
  };
})
