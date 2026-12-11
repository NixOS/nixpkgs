{
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
}:

let
  pname = "jagex-launcher";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.1.8";

  src = fetchurl {
    url = "https://rs-launcher-updates.runescape.com/production/linux/x64/releases/${version}/jagex-launcher-beta-linux-x86_64.AppImage";
    hash = "sha256-86ZSfIIwIvDHrBRIrZClpfUSKBasS3jMDjo/9nORmEs=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.2.1";

  src = fetchurl {
    url = "https://rs-launcher-updates.runescape.com/production/linux/x64/releases/${version}/jagex-launcher-beta-linux-x86_64.AppImage";
    hash = "sha256-T/EJk4LAKQk4/tK2vbScLZw0ApsWY+jDeM76a3/L/3g=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.1.8";

  src = fetchurl {
    url = "https://rs-launcher-updates.runescape.com/production/linux/x64/releases/${version}/jagex-launcher-beta-linux-x86_64.AppImage";
    hash = "sha256-86ZSfIIwIvDHrBRIrZClpfUSKBasS3jMDjo/9nORmEs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
    postExtract = ''
      # Remove updater configuration to prevent auto-update loops in read-only store
      rm $out/resources/app-update.yml
    '';
  };
in
appimageTools.wrapAppImage {
  # `src` stays the fetched AppImage and the extracted contents are passed
  # separately, like wrapType2 does internally. update-source-version relies on
  # `src` being the fetcher to locate the version-dependent URL and hash.
  inherit pname version src;

  contents = appimageContents;

  nativeBuildInputs = [ makeWrapper ];

  passthru.updateScript = ./update.sh;
  extraInstallCommands = ''
    install -Dm644 ${appimageContents}/jagex-launcher.png \
      $out/share/pixmaps/jagex-launcher.png

    install -Dm644 ${appimageContents}/jagex-launcher.desktop \
      $out/share/applications/${pname}.desktop

    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'

    wrapProgram $out/bin/${pname} \
      --set APPIMAGE_EXTRACT_AND_RUN 1 \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
  '';

  meta = {
    description = "Official Jagex Launcher for RuneScape game clients";
    homepage = "https://www.runescape.com/";
    downloadPage = "https://rs-launcher-updates.runescape.com/production/linux/x64/latest/";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "jagex-launcher";
    maintainers = with lib.maintainers; [
      orbsa
      iedame
    ];
    platforms = [ "x86_64-linux" ];
  };
}
