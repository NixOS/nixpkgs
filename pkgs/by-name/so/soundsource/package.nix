{
  lib,
  stdenvNoCC,
  fetchzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "soundsource";
  version = "6.3.1";

  src = fetchzip {
    url = "https://web.archive.org/web/20261215220031/https://cdn.rogueamoeba.com/soundsource/download/SoundSource.zip";
    hash = "sha256-kgwKfp4BqHRznOoSxhf8v1oodn8Npmnc95V5fCD4wvY=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/SoundSource.app"
    cp -R $src/. "$out/Applications/SoundSource.app/"

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    changelog = "https://rogueamoeba.com/support/releasenotes/?product=SoundSource";
    description = "Sound controller for macOS";
    homepage = "https://rogueamoeba.com/soundsource";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      emilytrau
      _4evy
      dfjay
    ];
    platforms = lib.platforms.darwin;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
