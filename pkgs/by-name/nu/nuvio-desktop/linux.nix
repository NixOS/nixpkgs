{
  pname,
  version,
  src,
  passthru,
  meta,

  appimageTools,
}:

let
  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit
    pname
    version
    src
    passthru
    meta
    ;
  executableName = "nuvio";

  extraPkgs =
    pkgs: with pkgs; [
      glib-networking
      mpv-unwrapped
      webkitgtk_4_1
    ];

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/Nuvio.desktop -t "$out"/share/applications
    install -Dm444 ${appimageContents}/Nuvio.png -t "$out"/share/icons/hicolor/256x256/apps

    substituteInPlace "$out"/share/applications/Nuvio.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=nuvio'
  '';
}
