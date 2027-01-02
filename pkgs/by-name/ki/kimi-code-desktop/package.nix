{
  lib,
  stdenvNoCC,
  fetchurl,
  buildFHSEnv,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  autoPatchelfHook,
  bintools,
  xdg-utils,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  gcc-unwrapped,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxkbcommon,
  libxscrnsaver,
  libxtst,
  nspr,
  nss,
  pango,
  systemdLibs,
  libayatana-appindicator,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  pipewire,
  wayland,
  mesa,
  vulkan-loader,
  systemdMinimal,
}:

let
  pname = "kimi-code-desktop";
  version = "1.6.1";

  src = fetchurl {
    url = "https://github.com/MoonshotAI/kimi-code/releases/download/kimi-code-desktop%40${version}/KimiCode-${version}-linux-amd64.deb";
    hash = "sha256-ypbGwrG+JrF9KPESgQ51iwXUo9K/jg0pfx0UXaWPKuI=";
  };

  # Keep the upstream desktop ID because the OAuth callback uses
  # the x-scheme-handler/kimi-code MIME type.
  desktopItem = makeDesktopItem {
    name = "kimi-code";
    desktopName = "Kimi Code";
    comment = "Kimi Code Desktop - Everything you love about Kimi Code, now on desktop";
    exec = "kimi-code-desktop %U";
    icon = "kimi-code";
    startupWMClass = "kimi-code";
    categories = [ "Development" ];
    mimeTypes = [ "x-scheme-handler/kimi-code" ];
    startupNotify = true;
    singleMainWindow = true;
  };

  unwrapped = stdenvNoCC.mkDerivation {
    inherit pname version src;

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
      gcc-unwrapped.lib
      glib
      gtk3
      libdrm
      libgbm
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxkbcommon
      libxscrnsaver
      libxtst
      nspr
      nss
      pango
      systemdLibs
    ];

    # These libraries are loaded with dlopen() and therefore are not
    # discovered through DT_NEEDED by autoPatchelfHook.
    runtimeDependencies = [
      libayatana-appindicator
      libglvnd
      libnotify
      libpulseaudio
      libsecret
      pipewire
      wayland
    ];

    desktopItems = [ desktopItem ];

    unpackPhase = ''
      runHook preUnpack
      ${lib.getExe' bintools "ar"} x $src
      tar xf data.tar.xz
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      # Keep bundled libraries next to the executable so that resources
      # such as libffmpeg.so continue to resolve as upstream expects.
      mkdir -p $out/lib $out/bin $out/share
      cp -a "opt/Kimi Code" $out/lib/kimi-code-desktop
      cp -a usr/share/icons $out/share/icons

      makeWrapper "$out/lib/kimi-code-desktop/kimi-code" "$out/bin/kimi-code-desktop" \
        --prefix LD_LIBRARY_PATH : "$out/lib/kimi-code-desktop" \
        --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
        --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS:$GSETTINGS_SCHEMAS_PATH"

      runHook postInstall
    '';

    meta = {
      description = "Desktop client for Kimi Code";
      homepage = "https://www.kimi.com/code";
      changelog = "https://www.kimi.com/code/docs/en/kimi-code-desktop/changelog.html";
      downloadPage = "https://github.com/MoonshotAI/kimi-code/releases";
      license = lib.licenses.mit;
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      maintainers = with lib.maintainers; [ xujinhua ];
      mainProgram = "kimi-code-desktop";
    };
  };
in
buildFHSEnv {
  inherit pname version;
  inherit (unwrapped) meta;

  # The FHS environment exposes the GPU stack through /usr/lib and
  # provides busctl for desktop portal detection.
  targetPkgs = _: [
    unwrapped
    gcc-unwrapped.lib
    libglvnd
    mesa
    libgbm
    vulkan-loader
    systemdMinimal
  ];

  runScript = "kimi-code-desktop";

  extraInstallCommands = ''
    ln -s ${unwrapped}/share $out/share
  '';
}
