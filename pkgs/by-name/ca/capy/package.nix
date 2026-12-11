{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
  makeWrapper,
  undmg,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libgbm,
  libGL,
  libpulseaudio,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  pipewire,
  systemdLibs,
  wayland,
}:

let
  pname = "capy";
  version = "0.11.0";

  sources = {
    x86_64-linux = fetchurl {
      url = "https://downloads.capy.ai/stable/capy-${version}-x64.tar.gz";
      hash = "sha256-iu94p3qRnA+9bLdfom3GPBTI13eFtRD97ntRD+RtlWI=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.capy.ai/stable/capy-${version}-arm64.tar.gz";
      hash = "sha256-pVH0/3jNG6Ay/UhYwW9cdiRcvYNmQXcohfQJ2yejvac=";
    };
    aarch64-darwin = fetchurl {
      url = "https://downloads.capy.ai/stable/Capy-${version}-arm64.dmg";
      hash = "sha256-gqdWOF2CJnXus+JF/2n1XS4mQTrGP3HViTbXRiSmp14=";
    };
  };

  src =
    sources.${stdenv.hostPlatform.system}
      or (throw "capy: unsupported system ${stdenv.hostPlatform.system}");

  meta = {
    description = "Desktop client for Capy, a platform for running AI coding agents in the cloud";
    homepage = "https://capy.ai";
    downloadPage = "https://capy.ai/download";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ pwnwriter ];
    platforms = builtins.attrNames sources;
    mainProgram = "capy";
  };

  linux = stdenv.mkDerivation (finalAttrs: {
    inherit
      pname
      version
      src
      meta
      ;

    strictDeps = true;
    __structuredAttrs = true;

    nativeBuildInputs = [
      autoPatchelfHook
      copyDesktopItems
      makeWrapper
    ];

    buildInputs = [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libgbm
      libpulseaudio
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      (lib.getLib stdenv.cc.cc)
    ];

    runtimeDependencies = [
      # Avoids "Zygote could not fork"
      systemdLibs
      libGL
      libpulseaudio
      pipewire
      wayland
    ];

    desktopItems = [
      (makeDesktopItem {
        name = "capy";
        desktopName = "Capy";
        comment = finalAttrs.meta.description;
        exec = "capy %U";
        icon = "capy";
        categories = [ "Development" ];
        startupWMClass = "Capy";
        mimeTypes = [ "x-scheme-handler/capy" ];
      })
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{bin,share/capy,share/icons/hicolor/512x512/apps}
      cp -r . $out/share/capy
      install -Dm644 resources/icon.png $out/share/icons/hicolor/512x512/apps/capy.png

      makeWrapper $out/share/capy/capy $out/bin/capy \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

      runHook postInstall
    '';
  });

  darwin = stdenv.mkDerivation {
    inherit
      pname
      version
      src
      meta
      ;

    strictDeps = true;
    __structuredAttrs = true;

    nativeBuildInputs = [
      undmg
      makeWrapper
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{Applications,bin}
      cp -r Capy.app $out/Applications/
      makeWrapper $out/Applications/Capy.app/Contents/MacOS/Capy $out/bin/capy

      runHook postInstall
    '';
  };
in
if stdenv.hostPlatform.isDarwin then darwin else linux
