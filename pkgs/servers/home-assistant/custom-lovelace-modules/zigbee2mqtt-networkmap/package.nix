{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  nodejs,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zigbee2mqtt-networkmap";
  version = "0.13.1";

  src = fetchFromGitHub {
    owner = "azuwis";
    repo = "zigbee2mqtt-networkmap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5ZmmicbRbvUdJq0RQWm4i1RGTuX7IMyG2tOplrjIdfM=";
  };

  offlineCache = fetchYarnDeps {
    inherit (finalAttrs) src;
    hash = "sha256-jYSdomm0WBGvYRG3zectF1qlN/ASQmK40oEAXU3kwnQ=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    nodejs
  ];

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -v dist/zigbee2mqtt-networkmap.js $out/

    runHook postInstall
  '';

  dontFixup = true;

  passthru.entrypoints = [ "zigbee2mqtt-networkmap.js" ];
  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/azuwis/zigbee2mqtt-networkmap/releases/tag/v${finalAttrs.version}";
    description = "Home Assistant Custom Card to show Zigbee2mqtt network map";
    homepage = "https://github.com/azuwis/zigbee2mqtt-networkmap";
    maintainers = with lib.maintainers; [ azuwis ];
    license = lib.licenses.mit;
  };
})
