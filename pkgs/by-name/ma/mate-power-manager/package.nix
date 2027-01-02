{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  gettext,
  glib,
  itstool,
  libxml2,
  mate-desktop,
  mate-panel,
  libnotify,
  libcanberra-gtk3,
  libsecret,
  dbus-glib,
  upower,
  gtk3,
  libtool,
  polkit,
  wrapGAppsHook3,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mate-power-manager";
  version = "1.28.1";
  outputs = [
    "out"
    "man"
  ];

  src = fetchurl {
    url = "https://pub.mate-desktop.org/releases/${lib.versions.majorMinor finalAttrs.version}/mate-power-manager-${finalAttrs.version}.tar.xz";
    sha256 = "jr3LdLYH6Ggza6moFGze+Pl7zlNcKwyzv2UMWPce7iE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    gettext
    dbus-glib # dbus-binding-tool
    itstool
    libtool
    libxml2 # xmllint
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    libcanberra-gtk3
    gtk3
    libsecret
    libnotify
    dbus-glib
    upower
    polkit
    mate-desktop
    mate-panel
  ];

  configureFlags = [
    "--enable-applets"
    "--sbindir=$(out)/bin"
  ];

  postPatch = ''
    # Fixes polkit popup after `nixos-rebuild switch`.
    substituteInPlace src/gpm-brightness.c \
      --replace-fail 'SBINDIR "/mate-power-backlight-helper' '"/run/current-system/sw/bin/mate-power-backlight-helper'
  '';

  enableParallelBuilding = true;

  passthru.updateScript = gitUpdater {
    url = "https://github.com/mate-desktop/mate-power-manager";
    odd-unstable = true;
    rev-prefix = "v";
  };

  meta = {
    description = "MATE Power Manager";
    homepage = "https://mate-desktop.org";
    license = with lib.licenses; [
      gpl2Plus
      fdl11Plus
    ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ chpatrick ];
    teams = [ lib.teams.mate ];
  };
})
