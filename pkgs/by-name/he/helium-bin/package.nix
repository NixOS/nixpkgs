{
  nix-update-script,
  qt6,
  libglvnd,
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  glib,
  nss,
  nspr,
  at-spi2-atk,
  at-spi2-core,
  dbus,
  cups,
  expat,
  libxkbcommon,
  alsa-lib,
  mesa,
  cairo,
  pango,
  systemd,
  libxcb,
  libx11,
  libxext,
  libxcomposite,
  libxdamage,
  libxfixes,
  libxrandr,
}:

let
  pname = "helium-bin";
  version = "0.23.4.1";

  sources = {
    x86_64-linux = fetchurl {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-x86_64_linux.tar.xz";
      hash = "sha256-Bez6BMWjKXBGFWr8y3LDli0hCPpG2VZjmeA6dj0/0/o=";
    };
    aarch64-linux = fetchurl {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-arm64_linux.tar.xz";
      hash = "sha256-OnyFcFCY4c+exTlobpVKfqtKsaY5QC0fG9nlJBC7QQ8=";
    };
  };

in
stdenv.mkDerivation {
  inherit pname version;
  dontWrapQtApps = true;
  strictDeps = true;
  __structuredAttrs = true;

  src =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    qt6.qtbase
    nss
    nspr
    at-spi2-atk
    at-spi2-core
    dbus
    cups
    expat
    libxkbcommon
    alsa-lib
    mesa
    cairo
    pango
    systemd
    libxcb
    libx11
    libxext
    libxcomposite
    libxdamage
    libxfixes
    libxrandr
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/lib/helium-bin $out/share/applications $out/share/icons/hicolor/256x256/apps

    cp -r ./* $out/lib/helium-bin/
    rm -f $out/lib/helium-bin/libqt5_shim.so
    ln -s $out/lib/helium-bin/helium-wrapper $out/bin/helium
    substituteInPlace $out/lib/helium-bin/helium-wrapper \
      --replace-fail 'export CHROME_VERSION_EXTRA="custom"' 'export CHROME_VERSION_EXTRA="NixOS"'

    cp helium.desktop $out/share/applications/
    cp product_logo_256.png $out/share/icons/hicolor/256x256/apps/helium.png
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libglvnd ]}"
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"
    )
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Privacy-first browser without distractions";
    homepage = "https://helium.computer/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = with lib.licenses; [
      gpl3Only
      bsd3
    ];
    maintainers = with lib.maintainers; [ ippyaku ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "helium";

  };
}
