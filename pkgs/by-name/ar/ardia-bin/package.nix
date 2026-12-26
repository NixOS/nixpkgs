{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  atk,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libgbm,
  libglvnd,
  libxcb,
  libxkbcommon,
  mesa,
  nspr,
  nss,
  pango,
  systemdLibs,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ardia-bin";
  version = "0.2.51";
  strictDeps = true;
  __structuredAttrs = true;

  # Linux x86_64 standalone tarball (also published as .deb/.rpm/AppImage).
  # Its lib/ardia/cli/ bundle is the same CLI tarball fetched separately
  # below, unpacked here so dispatch needs no mutable install step.
  src = fetchurl {
    url = "https://github.com/ardia-browser/ardia/releases/download/v${finalAttrs.version}/Ardia-${finalAttrs.version}-linux-x64.tar.xz";
    hash = "sha256-+mrvpR/2urPtmVXJZDXZU2diLowMl0ZnX54V+/dlikg=";
  };

  cliSrc = fetchurl {
    url = "https://github.com/ardia-browser/ardia/releases/download/v${finalAttrs.version}/ardia-cli-${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-7UUy81G8nJiqD18W7YUdWfkZPLAzQXG3aZewJZI2Vuo=";
  };

  sourceRoot = "ardia";
  dontBuild = true;

  # Strip corrupts the CLI's Bun payload in ardia-core: a stripped copy
  # fails every subcommand with `Script not found "<command>"`.
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    atk
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus.lib
    expat
    glib
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libgbm
    libxcb
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
  ];

  # Bundled Chromium libraries (libEGL, libvulkan, libwayland-client) sit
  # beside the main binary and are found through its $ORIGIN rpath.
  autoPatchelfFlags = [ "--preserve-origin" ];

  # The bundled Qt shims are dlopened only when Qt5/Qt6 is present.
  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
    "libQt6Core.so.6"
    "libQt6Gui.so.6"
    "libQt6Widgets.so.6"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p \
      "$out/lib/ardia" \
      "$out/bin" \
      "$out/share/applications" \
      "$out/share/icons/hicolor/256x256/apps"
    cp -R lib/ardia/. "$out/lib/ardia/"
    cp share/applications/*.desktop "$out/share/applications/"
    cp share/icons/hicolor/256x256/apps/ardia.png \
      "$out/share/icons/hicolor/256x256/apps/ardia.png"

    # Upstream's mutable CLI install layout, reconstructed in the store.
    # ardia-launch delegates to $ARDIA_CLI_HOME/current/bin/ardia when an
    # argument names a CLI command, so the single `ardia` entry point
    # dispatches exactly as an upstream install does.
    cliHome="$out/lib/ardia-cli-home"
    mkdir -p "$cliHome/${finalAttrs.version}"
    tar -xzf ${finalAttrs.cliSrc} -C "$cliHome/${finalAttrs.version}" --strip-components=1
    ln -s ${finalAttrs.version} "$cliHome/current"

    # The GPUI host dlopens libwayland-egl.so and ANGLE dlopens
    # libEGL.so.1; without these on the loader path no window ever maps
    # (verified live: process runs, niri shows no Ardia surface).
    makeWrapper "$out/lib/ardia/ardia-launch" "$out/bin/ardia" \
      --set-default ARDIA_CLI_HOME "$cliHome" \
      --prefix LD_LIBRARY_PATH : ${libglvnd}/lib:${mesa}/lib:${wayland}/lib \
      --set-default __EGL_VENDOR_LIBRARY_DIRS ${mesa}/share/glvnd/egl_vendor.d
    ln -s ../lib/ardia-cli-home/current/bin/ardia "$out/bin/ardia-cli"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    test -x "$out/bin/ardia"
    test -x "$out/lib/ardia/ardia-launch"
    grep -q '^Exec=ardia ' "$out/share/applications/ardia.desktop"
    test "$("$out/bin/ardia-cli" --version)" = "ardia 0.9.0"
    "$out/bin/ardia-cli" browse --help >/dev/null
    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Chromium browser with Arc-style sidebar and agent CLI control";
    homepage = "https://github.com/ardia-browser/ardia";
    changelog = "https://github.com/ardia-browser/ardia/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ repparw ];
    mainProgram = "ardia";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
})
