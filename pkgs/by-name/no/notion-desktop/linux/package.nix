{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  alsa-lib,
  at-spi2-core,
  autoPatchelfHook,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libGL,
  libdbusmenu,
  libgbm,
  libnotify,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  makeShellWrapper,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  speechd-minimal,
  systemdLibs,
  vulkan-loader,
  wayland,
  wrapGAppsHook3,
  xdg-utils,

  commandLineArgs ? "",
}:
let
  info = lib.importJSON ./source.json;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "notion-desktop";
  version = info.version;

  # Official tarball published for the Flathub package; it contains the
  # Flatpak application directory (`bin/`, `lib/`, `share/`).
  src = fetchurl (
    info.architectures.${stdenvNoCC.hostPlatform.parsed.cpu.name}
      or (throw "notion-desktop is not supported on ${stdenvNoCC.hostPlatform.system}")
  );

  sourceRoot = ".";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libgbm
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
    pipewire
    stdenv.cc.cc.lib
    systemdLibs
  ];

  # Appended to executable RUNPATHs by autoPatchelfHook for dlopen()'d libraries
  runtimeDependencies = map lib.getLib [
    alsa-lib # audio_proxy
    libGL
    libdbusmenu
    libnotify
    libpulseaudio
    libsecret
    libxcursor
    pciutils
    pipewire
    speechd-minimal
    vulkan-loader
    wayland
  ];

  dontStrip = true;
  # Run autoPatchelf manually in postFixup so the extra RUNPATH added to
  # progress_bar.node below is not overwritten by autoPatchelfPostFixup.
  dontAutoPatchelf = true;
  # The wrapper is created in postFixup to add the Wayland flags.
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib
    cp -a lib/com.notion.app.desktop.notion $out/lib/com.notion.app.desktop.notion
    cp -a share $out/share

    # Nix store paths cannot be setuid; Chromium uses the user namespace sandbox.
    rm -f $out/lib/com.notion.app.desktop.notion/chrome-sandbox

    # Replace the bundled vulkan-loader, as done for `electron`, so that
    # /run/opengl-driver ICDs are discovered on NixOS.
    ln -sf ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 $out/lib/com.notion.app.desktop.notion/libvulkan.so.1

    substituteInPlace $out/share/applications/com.notion.app.desktop.notion.desktop \
      --replace-fail 'Exec=electron-wrapper %u' $'Exec=notion-desktop %u\nStartupWMClass=notion'

    runHook postInstall
  '';

  # wrapGAppsHook3 provides makeBinaryWrapper, which cannot expand the shell
  # variables in --add-flags, hence makeShellWrapper.
  postFixup = ''
    autoPatchelf -- "$out"

    # Shared libraries do not get runtimeDependencies; progress_bar.node
    # dlopen()s libwayland-client.so.0 and libwayland-egl.so.1.
    patchelf --add-rpath "${lib.getLib wayland}/lib" \
      "$out/lib/com.notion.app.desktop.notion/resources/app.asar.unpacked/node_modules/@notionhq/desktop-native-ui/progress_bar.node"

    makeShellWrapper $out/lib/com.notion.app.desktop.notion/Notion $out/bin/notion-desktop \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}
  '';

  passthru.updateScript = {
    command = [ ../update/update.mjs ];
    supportedFeatures = [ "commit" ];
  };

  meta = {
    description = "App to write, plan, collaborate, and get organised";
    homepage = "https://www.notion.so/";
    downloadPage = "https://www.notion.com/desktop";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      xiaoxiangmoe
      phanirithvij
    ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "notion-desktop";
  };
})
