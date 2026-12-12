{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  makeDesktopItem,
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "mornye";
  version = "5.3.1";

  desktopItem = makeDesktopItem {
    name = "mornye";
    exec = "mornye %U";
    icon = "mornye";
    desktopName = "Mornye";
    comment = "Music player and library manager";
    categories = [
      "AudioVideo"
      "Audio"
      "Music"
      "Player"
    ];
    mimeTypes = [ "x-scheme-handler/mornye" ];
    terminal = false;
    startupNotify = true;
  };

  src = fetchurl {
    url = "https://github.com/mornyeapp/Mornye-Desktop/releases/download/v${finalAttrs.version}/Mornye-v${finalAttrs.version}-linux-${stdenv.hostPlatform.uname.processor}.AppImage";
    hash =
      {
        x86_64-linux = "sha256-ep1hRVVxQPNKYfgEUzWmyi9siOCrfUJdn066DtgqeFc=";
        aarch64-linux = "sha256-Ji5PrL8VNiTJBRe+OX7reB9t5tQBsSvkejoHPx6uD08=";
      }
      .${stdenv.hostPlatform.system};
  };

  extraPkgs =
    pkgs: with pkgs; [
      json-glib
      libepoxy
      mpv-unwrapped
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-libav
    ];

  extraInstallCommands = ''
    mkdir -p "$out/share"
    ln -s "${finalAttrs.desktopItem}/share/applications" "$out/share/"

    icon=$(find ${finalAttrs.contents} -type f -iname '*mornye*.png' -print -quit)
    if [ -n "$icon" ]; then
      install -Dm644 "$icon" "$out/share/icons/hicolor/256x256/apps/mornye.png"
    fi
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Desktop music player and library manager";
    homepage = "https://desktop.mornye.com";
    downloadPage = "https://github.com/mornyeapp/Mornye-Desktop/releases";
    license = lib.licenses.lgpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      gruvw
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "mornye";
  };
})
