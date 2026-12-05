{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  dpkg,
  makeDesktopItem,
  makeWrapper,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libnotify,
  libsecret,
  libxkbcommon,
  libxscrnsaver,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxshmfence,
  nspr,
  nss,
  pango,
  systemd,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "orca-ade";
  version = "1.4.285";

  # Upstream ships an Electron app only, so this repacks the official .deb.
  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${finalAttrs.version}/orca-ide_${finalAttrs.version}_amd64.deb";
    hash = "sha256-J1UuOihSx2Y7exdHE+NqimDSnSJeWyslO0w6rTlNzEs=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    dpkg
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret
    libxkbcommon
    libxscrnsaver
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxshmfence
    nspr
    nss
    pango
    systemd
  ];

  strictDeps = true;

  __structuredAttrs = true;

  # The bundled musl binaries belong to the sandboxed agent runtime.
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin
    cp -r opt/Orca $out/lib/orca-ade

    # Upstream's launcher finds the Electron binary next to resources/.
    makeWrapper $out/lib/orca-ade/resources/bin/orca-ide $out/bin/orca-ide \
      --chdir $out/lib/orca-ade
    ln -s orca-ide $out/bin/orca
    ln -s orca-ide $out/bin/orca-ade

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "orca-ide";
      desktopName = "Orca";
      genericName = "IDE";
      comment = finalAttrs.meta.description;
      exec = "orca-ade %U";
      icon = "orca-ide";
      terminal = false;
      categories = [
        "Development"
        "IDE"
      ];
      mimeTypes = [
        "text/markdown"
        "text/csv"
        "text/tab-separated-values"
        "x-scheme-handler/orca"
      ];
      startupWMClass = "orca";
      keywords = [
        "IDE"
        "agent"
        "AI"
        "coding"
        "terminal"
        "git"
        "worktree"
      ];
    })
  ];

  postInstall = ''
    mkdir -p $out/share
    cp -r usr/share/icons $out/share/
  '';

  meta = {
    description = "IDE for parallel agentic development";
    homepage = "https://github.com/stablyai/orca";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.sergioia-dev ];
    mainProgram = "orca-ade";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
