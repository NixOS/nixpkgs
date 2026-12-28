{
  lib,
  fetchurl,
  appimageTools,
  nix-update-script,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "hydralauncher";
  version = "4.4.3";
  src = fetchurl {
    url = "https://github.com/hydralauncher/hydra/releases/download/v${finalAttrs.version}/hydralauncher-${finalAttrs.version}.AppImage";
    hash = "sha256-2NxZVH9U6tjem/yPz870q0gY86ccmqa6YemXbUXcPdE=";
  };

  extraInstallCommands = ''
    install -Dm644 ${finalAttrs.contents}/usr/share/icons/hicolor/512x512/apps/hydralauncher.png \
      $out/share/icons/hicolor/512x512/apps/hydralauncher.png

    install -Dm644 ${finalAttrs.contents}/hydralauncher.desktop \
      $out/share/applications/hydralauncher.desktop
    substituteInPlace $out/share/applications/hydralauncher.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=hydralauncher'
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Game launcher with its own embedded bittorrent client";
    homepage = "https://github.com/hydralauncher/hydra";
    changelog = "https://github.com/hydralauncher/hydra/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ HeitorAugustoLN ];
    mainProgram = "hydralauncher";
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
