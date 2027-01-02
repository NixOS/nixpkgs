{
  lib,
  stdenvNoCC,
  fetchurl,
  android-tools,
  asar,
  copyDesktopItems,
  electron,
  makeDesktopItem,
  makeWrapper,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "sidequest";
  version = "1.5.0";

  src = fetchurl {
    url = "https://github.com/SideQuestVR/SideQuest/releases/download/v${finalAttrs.version}/SideQuest-${finalAttrs.version}.tar.xz";
    hash = "sha256-Awgd1aAtgXEymici+a8tgOh2HjY1smPAMjeNj8FCD7s=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    asar
    copyDesktopItems
    makeWrapper
  ];

  postPatch = ''
    asar extract resources/app.asar app

    # Use our resources instead of the ones next to the Electron binary
    substituteInPlace app/dist-electron/{bundled-resources,main,native-adb}.js \
      --replace-fail "process.resourcesPath" "'$out/share/sidequest'"

    # The microphone relay starts the app again, which needs the app path
    # because we don't ship our own Electron binary
    substituteInPlace app/dist-electron/main.js \
      --replace-fail "if (!electron_1.app.isPackaged)
            args.push(electron_1.app.getAppPath());" "args.push(electron_1.app.getAppPath());"

    # Updates are managed by Nix
    substituteInPlace app/dist-electron/updater.js \
      --replace-fail "return electron_1.app.isPackaged && !process.env['FLATPAK_ID'];" "return false;"
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/sidequest/platform-tools
    asar pack app $out/share/sidequest/app.asar
    cp resources/{adb-pairing-bridge.jar,icon.png,quest-mic-relay.apk} $out/share/sidequest
    ln -s ${lib.getExe' android-tools "adb"} $out/share/sidequest/platform-tools/adb
    install -Dm644 resources/icon.png $out/share/icons/hicolor/512x512/apps/sidequest.png

    makeWrapper ${lib.getExe electron} $out/bin/sidequest \
      --add-flags $out/share/sidequest/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --inherit-argv0

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "sidequest";
      exec = "sidequest %U";
      icon = "sidequest";
      desktopName = "SideQuest";
      genericName = "VR App Store";
      categories = [
        "Settings"
        "PackageManager"
      ];
      mimeTypes = [ "x-scheme-handler/sidequest" ];
    })
  ];

  meta = {
    description = "Open app store and side-loading tool for Android-based VR devices such as the Oculus Go, Oculus Quest or Moverio BT 300";
    homepage = "https://github.com/SideQuestVR/SideQuest";
    downloadPage = "https://github.com/SideQuestVR/SideQuest/releases";
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      joepie91
      rvolosatovs
    ];
    platforms = lib.platforms.linux;
    mainProgram = "sidequest";
  };
})
