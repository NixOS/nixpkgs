{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  copyDesktopItems,
  makeDesktopItem,
  wrapGAppsHook3,
  alsa-lib,
  curl,
  gst_all_1,
  gtk3,
  linux-pam,
  libayatana-appindicator,
  libglvnd,
  libpulseaudio,
  libva,
  libvdpau,
  libxcb,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  pipewire,
  systemd,
  xdotool,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hoptodesk";
  version = "1.46.90";
  __structuredAttrs = true;
  strictDeps = true;
  src = fetchurl {
    url = "https://dl.hoptodesk.com/releases/${finalAttrs.version}/hoptodesk.deb";
    hash = "sha256-mdzjp/PJs+ocEPDcHB4IWpBc2Rn0wXKkPv2pKjjlufs=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    dpkg
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    curl
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    gtk3
    linux-pam
    libpulseaudio
    libva
    libvdpau
    libxcb
    libxfixes
    (lib.getLib stdenv.cc.cc)
    systemd
    pipewire
    xdotool
    libxrandr
  ];

  runtimeDependencies = [
    libayatana-appindicator
    libglvnd
    libxkbcommon
    libxscrnsaver
    wayland
    xdotool
  ];

  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/share

    # Install binary
    install -Dm755 usr/bin/hoptodesk $out/lib/hoptodesk/hoptodesk

    # Install icons
    install -Dm644 usr/share/icons/hicolor/128x128/128x128.png \
      $out/share/icons/hicolor/128x128/apps/hoptodesk.png
    install -Dm644 usr/share/icons/hicolor/32x32/32x32.png \
      $out/share/icons/hicolor/32x32/apps/hoptodesk.png

    # Install systemd service
    install -Dm644 usr/share/hoptodesk/files/systemd/hoptodesk.service \
      $out/lib/systemd/system/hoptodesk.service
    substituteInPlace $out/lib/systemd/system/hoptodesk.service \
      --replace-quiet "/usr/bin/hoptodesk" "$out/bin/hoptodesk"

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper $out/lib/hoptodesk/hoptodesk $out/bin/hoptodesk \
      "''${gappsWrapperArgs[@]}"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "hoptodesk";
      desktopName = "HopToDesk";
      genericName = "Remote Desktop Software";
      comment = "Remote Desktop Software";
      exec = "hoptodesk %u";
      icon = "hoptodesk";
      terminal = false;
      type = "Application";
      startupNotify = true;
      categories = [
        "Network"
        "RemoteAccess"
        "GTK"
      ];
      keywords = [ "internet" ];
      mimeTypes = [ "x-scheme-handler/hoptodesk" ];
    })
  ];

  meta = {
    description = "Free, end-to-end encrypted remote desktop for all platforms";
    homepage = "https://www.hoptodesk.com";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      hoptodesk
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "hoptodesk";
  };
})
