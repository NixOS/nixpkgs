{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:
let
  info = lib.importJSON ./source.json;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "notion-desktop";
  version = info.version;

  src = fetchurl { inherit (info) url sha512; };

  sourceRoot = ".";
  nativeBuildInputs = [ unzip ];
  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    mv Notion.app $out/Applications/.

    runHook postInstall
  '';

  passthru.updateScript = {
    command = [ ../update/update.mjs ];
    supportedFeatures = [ "commit" ];
  };

  meta = {
    description = "App to write, plan, collaborate, and get organised";
    homepage = "https://www.notion.so/";
    downloadPage = "https://www.notion.com/desktop";
    license = lib.licenses.unfree;
    mainDarwinApp = "Notion.app";
    maintainers = with lib.maintainers; [
      xiaoxiangmoe
      pradyuman
    ];
    platforms = [
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
