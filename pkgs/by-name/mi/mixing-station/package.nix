{
  lib,
  stdenv,
  fetchzip,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  unzip,
  jre,
  libGL,
  libglvnd,
  libx11,
  libxext,
  libxcursor,
  libxrandr,
  libxi,
  libxxf86vm,
  libxinerama,
  libpulseaudio,
  udev,
  zenity,
  yad,
  which,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "mixing-station";
  version = "3.2.1";

  src = fetchzip {
    url = "https://mixingstation.app/backend/api/web/download/archive/mixing-station-pc/update/${finalAttrs.version}";
    name = "mixing-station-${finalAttrs.version}.zip";
    extension = "zip";
    hash = "sha256-HxP6m/nF2Sc0Im3fZutrWwUu36RVFjX7xPps7WT7s2Q=";
    stripRoot = false;
  };

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
    unzip
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "mixing-station";
      desktopName = "Mixing Station";
      comment = "Remote control app for digital audio mixers";
      exec = "mixing-station";
      icon = "mixing-station";
      categories = [
        "AudioVideo"
        "Audio"
        "Mixer"
      ];
    })
  ];

  dontBuild = true;

  installPhase =
    let
      runtimeLibs = lib.makeLibraryPath [
        libGL
        libglvnd
        libx11
        libxext
        libxcursor
        libxrandr
        libxi
        libxxf86vm
        libxinerama
        libpulseaudio
        udev
      ];
      dialogTools = [
        zenity
        yad
        which
      ];
    in
    ''
      runHook preInstall
      install -Dm644 mixing-station-desktop.jar \
        "$out/share/mixing-station/mixing-station-desktop.jar"
      makeWrapper "${jre}/bin/java" "$out/bin/mixing-station" \
            --add-flags "-Dawt.useSystemAAFontSettings=gasp" \
            --add-flags "-jar $out/share/mixing-station/mixing-station-desktop.jar" \
            --prefix LD_LIBRARY_PATH : "${runtimeLibs}" \
            --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib" \
            --suffix PATH : "${lib.makeBinPath dialogTools}"
      unzip -p mixing-station-desktop.jar html/favicon.png > mixing-station.png
      install -Dm644 mixing-station.png "$out/share/pixmaps/mixing-station.png"
      runHook postInstall
    '';

  meta = {
    description = "Remote control app for digital audio mixers (XAir, X32, dLive, etc.)";
    homepage = "https://mixingstation.app";
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "mixing-station";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ korny666 ];
  };
})
