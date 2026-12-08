{
  appimageTools,
  fetchurl,
  lib,
}:

let
  pname = "music0-bin";
  version = "1.0.3";

  src = fetchurl {
    url = "https://github.com/ARYAN007H/music0/releases/download/v${version}/music0-linux-x86_64.AppImage";
    hash = "sha256-Iz8JijFxf/A05djMJt03szd+xidXduxWQkkSjyM9pP4=";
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
    ];

  extraInstallCommands = ''
    # Older nixpkgs names the launcher after pname-version; current ones use
    # pname. Normalise to the plain command name in both cases.
    if [ -e $out/bin/music0-bin-${version} ]; then
      mv $out/bin/music0-bin-${version} $out/bin/music0-bin
    fi

    install -m 444 -D ${appimageContents}/io.github.aryan007h.Music0.desktop \
      $out/share/applications/io.github.aryan007h.Music0.desktop
    substituteInPlace $out/share/applications/io.github.aryan007h.Music0.desktop \
      --replace-fail "Exec=music0" "Exec=music0-bin"

    install -m 444 -D ${appimageContents}/io.github.aryan007h.Music0.png \
      $out/share/icons/hicolor/512x512/apps/io.github.aryan007h.Music0.png
  '';

  meta = {
    description = "Material 3 music player for a local library and online streaming";
    homepage = "https://github.com/ARYAN007H/music0";
    license = lib.licenses.mit;
    mainProgram = "music0-bin";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = [ lib.maintainers.aryan007h ];
  };
}
