{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  writeShellApplication,
  curl,
  gnused,
  common-updater-scripts,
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
    hash = "sha256-dYDJBKSGe4QPS9xDu+R/IDoUiJPpaaF0XhGjLM4ctK0=";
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
    libnotify
  ];

  # autoPatchelfHook only adds runtimeDependencies to dynamic executables,
  # not to shared libraries. libGLESv2.so dlopens libGL.so.1 and libEGL.so.1
  # from libglvnd, so add libglvnd to its RUNPATH via appendRunpaths.
  appendRunpaths = lib.makeLibraryPath [
    libglvnd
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

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-binance";
    runtimeInputs = [
      curl
      gnused
      common-updater-scripts
    ];
    text = ''
      yml=$(curl -fsSL https://ftp.binance.com/electron-desktop/linux/production/latest-linux.yml)
      version=$(sed -n '/^version:/{s/^version:[[:space:]]*//;s/[[:space:]]*$//;p;q;}' <<< "$yml")
      update-source-version "''${UPDATE_NIX_ATTR_PATH:-binance}" "$version"
    '';
  });
  meta = {
    description = "Binance desktop application";
    homepage = "https://www.binance.com/";
    mainProgram = "binance";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ Ruixi-rebirth ];
    platforms = [ "x86_64-linux" ];
  };
})
