{
  lib,
  stdenv,
  stdenvNoCC,
  autoPatchelfHook,
  cacert,
  gnupg,
  makeShellWrapper,
  ostree,
  patchelf,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,

  # runtime
  alsa-lib,
  at-spi2-core,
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
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  speechd-minimal,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,

  commandLineArgs ? "",
  meta ? { },
  updateScript ? ./update.sh,
}:

let
  appId = "com.notion.app.desktop.notion";
  remote = "https://app.linux-packages.notion.com";

  sources = {
    x86_64-linux = {
      commit = "9724a04b3ced9854d16cf72194e4ba485d4550a1dc2073be6fc4f9255caba35c";
      hash = "sha256-jE99PHRUXNtKUfk8NuUJcNmSJOojeSSbdfvOQTXgtc4=";
    };
    aarch64-linux = {
      commit = "058f840afcf55c49c10e59d1d4eab41f71343eedcff7a83bbf61a4ab01694b63";
      hash = "sha256-hQ6rey4jUGJmgPEOV5/armnCp7cezAxQPnROqoxNt4k=";
    };
  };

  sourceInfo =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  fetchOstree =
    {
      name,
      url,
      commit,
      gpgKey,
      hash,
    }:
    stdenvNoCC.mkDerivation {
      inherit
        name
        url
        commit
        gpgKey
        ;

      nativeBuildInputs = [
        cacert
        gnupg
        ostree
        patchelf
        writableTmpDirAsHomeHook
      ];

      strictDeps = true;

      outputHashMode = "recursive";
      outputHash = hash;

      buildCommand = ''
        ostree init --repo=repo --mode=bare-user-only
        ostree --repo=repo config set core.min-free-space-percent 0
        ostree --repo=repo remote add --gpg-import=$gpgKey notion "$url"
        ostree --repo=repo pull notion "$commit"
        ostree --repo=repo checkout --user-mode "$commit" flatpak

        # Keep only the Electron payload and desktop/icon exports; drop zypak & bundled libs
        mkdir -p "$out/lib" "$out/share"
        cp -a "flatpak/files/lib/${appId}" "$out/lib/${appId}"
        cp -a "flatpak/export/share/applications" "$out/share/applications"
        cp -a "flatpak/export/share/icons" "$out/share/icons"

        # Remove upstream's hardcoded /nix/store RUNPATH inside the FOD so Nix's
        # FOD reference scanner can never fail on an accidental hash collision
        patchelf --remove-rpath \
          "$out/lib/${appId}/resources/app.asar.unpacked/node_modules/node-pipewire/dist/binding/napi-v6/index.node"
      '';
    };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "notion-app";
  version = "7.49.0";

  src = fetchOstree {
    name = "notion-app-${finalAttrs.version}-src";
    url = remote;
    inherit (sourceInfo) commit hash;
    gpgKey = ./notion.pgp;
  };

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

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  # Run autoPatchelf manually in postFixup so we can patch progress_bar.node without
  # using appendRunpaths (which would rewrite and corrupt static-pie binaries)
  dontAutoPatchelf = true;
  # Wrap only the final entrypoint in postFixup instead of every helper binary
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/notion-app" "$out/bin"
    cp -a "lib/${appId}/." "$out/lib/notion-app/"

    # Drop chrome-sandbox since Nix store paths cannot be setuid
    rm -f "$out/lib/notion-app/chrome-sandbox"

    # Replace bundled vulkan-loader so /run/opengl-driver ICDs are discovered on NixOS
    ln -sf "${lib.getLib vulkan-loader}/lib/libvulkan.so.1" "$out/lib/notion-app/libvulkan.so.1"

    # Desktop entry
    install -Dm644 \
      "share/applications/${appId}.desktop" \
      "$out/share/applications/${appId}.desktop"
    substituteInPlace "$out/share/applications/${appId}.desktop" \
      --replace-fail "Exec=electron-wrapper %u" $'Exec=notion-app %U\nStartupWMClass=notion'

    # Icons
    for icon in share/icons/hicolor/*/apps/${appId}.png; do
      size="''${icon#share/icons/hicolor/}"
      size="''${size%%/*}"
      install -Dm644 "$icon" \
        "$out/share/icons/hicolor/$size/apps/${appId}.png"
    done

    runHook postInstall
  '';

  # Run in postFixup so wrapGAppsHook3 has already populated gappsWrapperArgs
  postFixup = ''
    autoPatchelf -- "$out"
    patchelf --add-rpath "${lib.getLib wayland}/lib" \
      "$out/lib/notion-app/resources/app.asar.unpacked/node_modules/@notionhq/desktop-native-ui/progress_bar.node"

    makeShellWrapper "$out/lib/notion-app/Notion" "$out/bin/notion-app" \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}

    ln -s notion-app "$out/bin/notion-desktop"
  '';

  passthru = {
    inherit updateScript;
  };

  meta = meta // {
    mainProgram = "notion-app";
  };
})
