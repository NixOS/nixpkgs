{
  lib,
  stdenvNoCC,
  appimageTools,
  fetchurl,
  makeWrapper,
  undmg,
}:

let
  pname = "tutanota-desktop";
  version = "377.261215.0";

  linuxSrc = fetchurl {
    url = "https://github.com/tutao/tutanota/releases/download/tutanota-desktop-release-${version}/tutanota-desktop-linux.AppImage";
    hash = "sha256-C3PeDZtRfXy0MSKSdLSy15ZiFGOUg+xt4DkddplwKHU=";
  };

  darwinSrc = fetchurl {
    url = "https://github.com/tutao/tutanota/releases/download/tutanota-desktop-release-${version}/tutanota-desktop-mac.dmg";
    hash = "sha256-szE89Pbndaqkl0zoFY+xqqYAYhbKij20N2p8L9Z/JDM=";
  };

  passthru = {
    updateScript = ./update.sh;
    sources = {
      linux = linuxSrc;
      darwin = darwinSrc;
    };
  };

  meta = {
    description = "Tuta official desktop client";
    homepage = "https://tuta.com/";
    changelog = "https://github.com/tutao/tutanota/releases/tag/tutanota-desktop-release-${version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      s0ssh
      Plarpoon
    ];
    mainProgram = "tutanota-desktop";
    platforms = lib.platforms.darwin ++ [ "x86_64-linux" ];
  };

  linux =
    let
      appimageContents = appimageTools.extract {
        inherit pname version;
        src = linuxSrc;

        # This disables Tuta's own autoupdater.
        postExtract = ''
          rm $out/resources/app-update.yml
        '';
      };
    in
    appimageTools.wrapAppImage {
      inherit
        pname
        version
        passthru
        meta
        ;
      src = appimageContents;

      extraPkgs = pkgs: [ pkgs.libsecret ];

      nativeBuildInputs = [ makeWrapper ];

      # Tuta's desktop integration writes $APPIMAGE (falling back to the
      # versioned store path of the electron binary) into the Exec= line of the
      # .desktop/autostart entries and into its "do not ask again" list. Point
      # this at the stable command name so these survive package updates.
      extraInstallCommands = ''
        install -Dm 444 ${appimageContents}/tutanota-desktop.desktop -t $out/share/applications
        cp -r ${appimageContents}/usr/share/icons/. $out/share/icons

        substituteInPlace $out/share/applications/tutanota-desktop.desktop \
          --replace-fail 'Exec=AppRun' 'Exec=${pname}'

        wrapProgram $out/bin/tutanota-desktop \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
          --set APPIMAGE ${pname}
      '';
    };

  darwin = stdenvNoCC.mkDerivation {
    inherit
      pname
      version
      passthru
      meta
      ;
    src = darwinSrc;

    sourceRoot = ".";

    nativeBuildInputs = [
      undmg
      makeWrapper
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/Applications"
      cp -R "Tuta Mail.app" "$out/Applications/"
      makeWrapper "$out/Applications/Tuta Mail.app/Contents/MacOS/Tuta Mail" "$out/bin/tutanota-desktop"

      runHook postInstall
    '';
  };
in
if stdenvNoCC.hostPlatform.isDarwin then darwin else linux
