{
  lib,
  stdenv,
  buildPackages,
  fetchurl,
  testers,
  autoPatchelfHook,
  addDriverRunpath,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  bashNonInteractive,
  cairo,
  coreutils,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  libdrm,
  libexif,
  libgbm,
  libglvnd,
  libkrb5,
  libpulseaudio,
  libuuid,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  qt6,
  kdePackages,
  snappy,
  speechd-minimal,
  systemdLibs,
  udev,
  vulkan-loader,
  wayland,
  widevine-cdm,
  xdg-utils,
  zlib,
  commandLineArgs ? "",
  enableWidevine ? false,
  pulseSupport ? stdenv.hostPlatform.isLinux,
  libvaSupport ? stdenv.hostPlatform.isLinux,
  kerberosSupport ? stdenv.hostPlatform.isLinux,
  plasmaSupport ? false,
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

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  deps = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    gtk4
    libdrm
    libexif
    libgbm
    libglvnd
    libuuid
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    nspr
    nss
    pango
    pciutils
    pipewire
    qt6.qtbase
    snappy
    speechd-minimal
    systemdLibs
    udev
    vulkan-loader
    wayland
    zlib
  ]
  ++ lib.optional pulseSupport libpulseaudio
  ++ lib.optional libvaSupport libva
  ++ lib.optional kerberosSupport libkrb5
  ++ lib.optionals plasmaSupport [
    stdenv.cc.cc.lib
    qt6.qtwayland
    kdePackages.plasma-integration
    kdePackages.breeze
  ];

  rpath = lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname version;

  __structuredAttrs = true;
  strictDeps = true;

  src = source;

  dontConfigure = true;
  dontBuild = true;
  dontWrapQtApps = true;
  doInstallCheck = true;

  nativeBuildInputs = [
    autoPatchelfHook
    (buildPackages.wrapGAppsHook3.override { makeWrapper = buildPackages.makeShellWrapper; })
  ];

  buildInputs = deps ++ [
    adwaita-icon-theme
    bashNonInteractive
    gsettings-desktop-schemas
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/lib/helium-bin" "$out/share/applications" "$out/share/icons/hicolor/256x256/apps"
    cp -a ./* "$out/lib/helium-bin/"

    rm -f "$out/lib/helium-bin/libqt5_shim.so"

    substituteInPlace "$out/lib/helium-bin/helium-wrapper" \
      --replace-fail 'CHROME_WRAPPER' 'WRAPPER' \
      --replace-fail 'export CHROME_VERSION_EXTRA="custom"' 'export CHROME_VERSION_EXTRA="NixOS"'

    ln -s "$out/lib/helium-bin/helium-wrapper" "$out/bin/helium"

    rm -f "$out/lib/helium-bin/libvulkan.so.1"
    ln -s "${lib.getLib vulkan-loader}/lib/libvulkan.so.1" "$out/lib/helium-bin/libvulkan.so.1"

    ${lib.optionalString enableWidevine ''
      ln -s "${widevine-cdm}/share/google/chrome/WidevineCdm" "$out/lib/helium-bin/WidevineCdm"
    ''}
     cp "$out/lib/helium-bin/helium.desktop" "$out/share/applications/helium.desktop"
    substituteInPlace "$out/share/applications/helium.desktop" \
      --replace-fail 'Exec=helium' "Exec=$out/bin/helium"

    ln -s "$out/lib/helium-bin/product_logo_256.png" "$out/share/icons/hicolor/256x256/apps/helium.png"

    runHook postInstall
  '';
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${rpath}"
      --prefix XDG_DATA_DIRS : "${addDriverRunpath.driverLink}/share"
      --suffix PATH : "${
        lib.makeBinPath [
          xdg-utils
          coreutils
        ]
      }"
      --set CHROME_WRAPPER helium
      --prefix QT_PLUGIN_PATH : "${qt6.qtbase}/${qt6.qtbase.qtPluginPrefix}"
      ${lib.optionalString plasmaSupport ''
        --prefix QT_PLUGIN_PATH : "${qt6.qtwayland}/${qt6.qtbase.qtPluginPrefix}"
        --prefix QT_PLUGIN_PATH : "${kdePackages.plasma-integration}/${qt6.qtbase.qtPluginPrefix}"
        --prefix QT_PLUGIN_PATH : "${kdePackages.breeze}/${qt6.qtbase.qtPluginPrefix}"
        --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qt6.qtwayland}/${qt6.qtbase.qtQmlPrefix}"
      ''}
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
      --add-flags "--custom-update-server-url=about:blank"
      --add-flags "--simulate-outdated-no-au='Tue, 31 Dec 2099 23:59:59 GMT'"
      ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}
    )
  '';
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/helium" --version
    runHook postInstallCheck
  '';

  passthru = {
    updateScript = ./update.sh;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Privacy-first browser without distractions";
    homepage = "https://helium.computer";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license =
      if enableWidevine then
        lib.licenses.unfree
      else
        with lib.licenses;
        [
          gpl3Only
          bsd3
        ];
    maintainers = with lib.maintainers; [
      ippyaku
      wini
    ];
    platforms = builtins.attrNames sources;
    mainProgram = "helium";
  };
})
