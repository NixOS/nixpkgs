{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  imagemagick,
  makeWrapper,
}:

let
  pname = "fluxer-bin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2026.1206.41017";
=======
<<<<<<< HEAD
  version = "2026.1206.41017";
=======
  version = "2026.1213.22759";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2026.1213.22759";
=======
  version = "2026.1206.41017";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  sources = {
    x86_64-linux = {
      arch = "x64";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-ITPctJfYit8gY6al/NiEZHQfD2d2fcqbOpz57QUh5Do=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-o2euLqeNabmgOiJRPvlEv+9EtUvuBhh6jQ30xeCoNwE=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-0mFveV3gSR+9mhuLIMYpCB8/1hWtEhVEH+euWmxhYzc=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-ZesrH1Jr8fQ5raQkf4uLMDr3UTLLwXgJphdTOZ3qzy8=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      hash = "sha256-ITPctJfYit8gY6al/NiEZHQfD2d2fcqbOpz57QUh5Do=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-o2euLqeNabmgOiJRPvlEv+9EtUvuBhh6jQ30xeCoNwE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };

  source = sources.${stdenv.hostPlatform.system} or sources.x86_64-linux;

  src = fetchurl {
    name = "${pname}-${version}.AppImage";
    url = "https://pkgs.fluxer.com/desktop/stable/linux/${source.arch}/${version}/appimage";
    inherit (source) hash;
  };

  upstreamName = "fluxer";
  desktopName = "app.fluxer.FluxerDesktop";
  optBinary = "/opt/Fluxer/fluxer";

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [
    imagemagick
    makeWrapper
  ];

  extraPkgs =
    pkgs: with pkgs; [
      libnotify # desktop notifications
      libappindicator # tray icon
      libdbusmenu-gtk3 # libappindicator dependency
      speechd-minimal # Chromium text-to-speech

      libva.out
    ];

  profile = ''
    export FLUXER_DISABLE_DESKTOP_FILE=1
  '';

  extraInstallCommands = ''
    wrapProgram $out/bin/${pname} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations,WebRTCPipeWireCapturer --enable-wayland-ime=true}}"

    install -Dm444 ${appimageContents}/${desktopName}.desktop -t $out/share/applications

    substituteInPlace $out/share/applications/${desktopName}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}' \
      --replace-fail '"${optBinary}"' '${pname}'

    install -Dm444 \
      ${appimageContents}/usr/share/icons/hicolor/1024x1024/apps/${upstreamName}.png \
      $out/share/icons/hicolor/1024x1024/apps/${upstreamName}.png

    for size in 16 24 32 48 64 128 256 512; do
      dir=$out/share/icons/hicolor/''${size}x''${size}/apps
      mkdir -p "$dir"
      magick \
        ${appimageContents}/usr/share/icons/hicolor/1024x1024/apps/${upstreamName}.png \
        -resize ''${size}x''${size} "$dir/${upstreamName}.png"
    done
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Free and open source instant messaging and VoIP chat app (stable channel)";
    longDescription = ''
      Fluxer is a self-hostable chat platform with messaging, voice, video and
      communities. This packages the stable channel.
    '';
    homepage = "https://fluxer.app";
    downloadPage = "https://fluxer.app/download";
    changelog = "https://fluxer.app/blog";
    license = lib.licenses.agpl3Plus;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ cashewna ];
    platforms = lib.attrNames sources;
    mainProgram = pname;
  };
}
