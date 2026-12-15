{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libsecret,
  libuuid,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  libxtst,
  nspr,
  nss,
  pango,
  systemd,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "jlcone";
  version = "1.0.74";

  src = fetchurl {
    url = "https://rs.jlcpcb.com/static/APP/app_version/jlcone-${finalAttrs.version}.deb";
    hash = "sha256-0heMl6KVhGYOc0cQv4QPLBOcmHVBvOIQtcDOVxBoO3o=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret
    libuuid
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxscrnsaver
    libxtst
    nspr
    nss
    pango
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = [
    (lib.getLib systemd)
    libnotify
    libsecret
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  # wrapGAppsHook3 wraps manually below to add extra flags
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/share
    cp -r opt/JLCONE $out/opt/JLCONE
    cp -r usr/share/icons $out/share/icons

    # The setuid sandbox helper cannot work from the Nix store
    rm -f $out/opt/JLCONE/chrome-sandbox

    install -Dm644 usr/share/applications/jlcone.desktop \
      $out/share/applications/jlcone.desktop
    substituteInPlace $out/share/applications/jlcone.desktop \
      --replace-fail "Exec=/opt/JLCONE/jlcone" "Exec=jlcone"

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper $out/opt/JLCONE/jlcone $out/bin/jlcone \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libglvnd ]} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"
  '';

  meta = {
    description = "JLCPCB desktop client for ordering PCBs, uploading Gerbers and tracking orders";
    homepage = "https://jlcone.com/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = with lib.maintainers; [ the-bober ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "jlcone";
  };
})
