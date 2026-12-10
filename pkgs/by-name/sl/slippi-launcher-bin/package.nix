{
  lib,
  appimageTools,
  fetchurl,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "slippi-launcher-bin";
  version = "2.15.2";

  src = fetchurl {
    url = "https://github.com/project-slippi/slippi-launcher/releases/download/v${finalAttrs.version}/Slippi-Launcher-${finalAttrs.version}-x86_64.AppImage";
    hash = "sha256-Gq4JuCrKfdUd0Qmc6QslIDncEFCfFwjt1VAekXiZHJY=";
  };

  extraPkgs = pkgs: [ pkgs.curl ];

  extraInstallCommands = ''
    # Desktop entry.
    install -m 444 -D ${finalAttrs.contents}/slippi-launcher.desktop $out/share/applications/slippi-launcher.desktop

    # Icon.
    install -m 444 -D ${finalAttrs.contents}/slippi-launcher.png $out/share/pixmaps/slippi-launcher.png

    # Point to the right file.
    substituteInPlace $out/share/applications/slippi-launcher.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=slippi-launcher'
  '';

  meta = {
    description = "The way to play Slippi Online and watch replays";
    longDescription = "The Slippi Launcher acts as a one stop shop for everything Slippi related. It handles updating Slippi Dolphin, playing Slippi Online, launching and analyzing replays, and more";
    homepage = "https://slippi.gg";
    downloadPage = "https://github.com/project-slippi/slippi-launcher";
    changelog = "https://github.com/project-slippi/slippi-launcher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ andrewfield ];
    mainProgram = "slippi-launcher";
    platforms = lib.intersectLists lib.platforms.linux lib.platforms.x86_64;
  };
})
