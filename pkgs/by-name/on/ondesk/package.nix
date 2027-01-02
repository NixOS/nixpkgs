{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  writeShellScript,
  curl,
  jq,
  common-updater-scripts,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libappindicator,
  libdrm,
  libgbm,
  libGL,
  libnotify,
  libpulseaudio,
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
  libxshmfence,
  nspr,
  nss,
  pango,
  pipewire,
  systemd,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ondesk";
  version = "0.6.0";

  # The loader only: Electron and the loader's app.asar. At run time the loader fetches the signed
  # onDesk releases matching the user's openDesk instance into ~/.config/onDesk and verifies them.
  src = fetchurl {
    url = "https://gitlab.axiq.eu/dev/products/ondesk/ondesk-app/-/releases/loader-v${finalAttrs.version}/downloads/onDesk-${finalAttrs.version}-amd64.deb";
    hash = "sha256-OtiT5HuzKHP/3tGuTvbAW68Jp8CXLrk2OjiO8m+wf88=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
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
    glib
    gtk3
    libdrm
    libgbm
    libuuid
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxshmfence
    nspr
    nss
    pango
  ];

  # dlopen()ed by Electron at run time.
  runtimeDependencies = [
    libGL
    libappindicator
    libnotify
    libpulseaudio
    libsecret
    pipewire
    (lib.getLib systemd)
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share
    cp -r opt $out/opt
    cp -r usr/share/icons $out/share/icons
    install -Dm644 usr/share/applications/ondesk.desktop $out/share/applications/ondesk.desktop
    rm -f $out/opt/onDesk/resources/apparmor-profile

    substituteInPlace $out/share/applications/ondesk.desktop \
      --replace-fail "Exec=/opt/onDesk/ondesk" "Exec=ondesk"

    makeWrapper $out/opt/onDesk/ondesk $out/bin/ondesk \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  passthru.updateScript = writeShellScript "update-ondesk" ''
    set -euo pipefail
    PATH=${
      lib.makeBinPath [
        curl
        jq
        common-updater-scripts
      ]
    }:$PATH
    version=$(curl -sfL "https://gitlab.axiq.eu/api/v4/projects/dev%2Fproducts%2Fondesk%2Fondesk-app/releases?per_page=100" \
      | jq -r '[.[].tag_name | select(test("^loader-v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("loader-v")]
               | sort_by(split(".") | map(tonumber)) | last')
    update-source-version ondesk "$version"
  '';

  meta = {
    description = "Desktop client for openDesk";
    homepage = "https://gitlab.axiq.eu/dev/products/ondesk/ondesk-app";
    changelog = "https://gitlab.axiq.eu/dev/products/ondesk/ondesk-app/-/blob/main/app/LOADER-CHANGELOG.md";
    license = lib.licenses.eupl12;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ thorsten-at-axiq ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ondesk";
  };
})
