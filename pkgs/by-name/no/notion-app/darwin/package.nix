{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  meta ? { },
  updateScript ? ./update.mjs,
}:
let
  info = lib.importJSON ./source.json;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "notion-app";
  version = info.version;

  src = fetchurl { inherit (info) url hash; };

  sourceRoot = ".";
  nativeBuildInputs = [ unzip ];
  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    mv Notion.app $out/Applications

    runHook postInstall
  '';

  passthru = {
    inherit updateScript;
  };

  meta = meta // {
    mainDarwinApp = "Notion.app";
  };
})
