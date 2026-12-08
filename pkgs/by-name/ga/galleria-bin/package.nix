{
  appimageTools,
  fetchurl,
  lib,
}:

let
  pname = "galleria-bin";
  version = "0.27.9";

  src = fetchurl {
    url = "https://github.com/ARYAN007H/galleria/releases/download/v${version}/Galleria.Expressive_${version}_amd64.AppImage";
    hash = "sha256-LiIYCuiJNYU9ZVTZ5I1bTzCLKTFp541EyMk3RZkxyQM=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs =
    pkgs: with pkgs; [
      alsa-lib
      libGL
      libxkbcommon
      webkitgtk_4_1
    ];

  extraInstallCommands = ''
    # Older nixpkgs names the launcher after pname-version; current ones use
    # pname. Normalise to the plain command name in both cases.
    if [ -e $out/bin/galleria-bin-${version} ]; then
      mv $out/bin/galleria-bin-${version} $out/bin/galleria-bin
    fi

    install -m 444 -D ${appimageContents}/usr/share/applications/"Galleria Expressive.desktop" \
      $out/share/applications/galleria.desktop
    substituteInPlace $out/share/applications/galleria.desktop \
      --replace-fail "Exec=galleria_expressive" "Exec=galleria-bin"

    cp -r ${appimageContents}/usr/share/icons $out/share
    install -m 444 -D ${appimageContents}/"Galleria Expressive.png" \
      $out/share/pixmaps/galleria_expressive.png
  '';

  meta = {
    description = "Offline-first photo library and RAW developer with a Material 3 Liquid Glass interface";
    homepage = "https://github.com/ARYAN007H/galleria";
    license = lib.licenses.asl20;
    mainProgram = "galleria-bin";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = [ lib.maintainers.aryan007h ];
  };
}
