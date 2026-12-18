{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  procps,
  alsa-lib,
  at-spi2-core,
  gtk3,
  libgbm,
  libglvnd,
  libnotify,
  libsecret,
  libxscrnsaver,
  libxtst,
  nss,
  xdg-utils,
  commandLineArgs ? "",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "binance";
  version = "2.6.1";

  src = fetchurl {
    url = "https://download.binance.com/desktop/linux/production/binance-${finalAttrs.version}-amd64-linux.deb";
    hash = "sha512-plYOMx1lt+/esU8bRVmNVNmtJCoZalaPCPkoDUlrGV7TzeRfZ2xeVzSem0HJYfGsLSZCZ7OY/w4EGbAE1IFmPA==";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
    at-spi2-core
    gtk3
    libgbm
    libsecret
    libxscrnsaver
    libxtst
    nss
  ];

  runtimeDependencies = [
    libglvnd
    libnotify
  ];

  strictDeps = true;
  __structuredAttrs = true;
  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/binance $out/share
    cp -r opt/Binance/* $out/lib/binance/
    cp -r usr/share/* $out/share/

    # Disable built-in auto-updater.
    rm -f "$out/lib/binance/resources/app-update.yml" \
      "$out/lib/binance/resources/package-type"

    substituteInPlace "$out/share/applications/binance.desktop" \
      --replace-fail "/opt/Binance/binance" "$out/bin/binance"

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper "$out/lib/binance/binance" "$out/bin/binance" \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : "${
        lib.makeBinPath [
          # Used at runtime for periodic resource monitoring
          procps
          xdg-utils
        ]
      }" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags ${lib.escapeShellArg commandLineArgs}
  '';

  meta = {
    description = "Binance Desktop Application";
    homepage = "https://www.binance.com/";
    mainProgram = "binance";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ Ruixi-rebirth ];
    platforms = [ "x86_64-linux" ];
  };
})
