{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  gettext,
  itstool,
  dbus-glib,
  glib,
  gtk3,
  gucharmap,
  libmateweather,
  libnl,
  libwnck,
  libgtop,
  libxml2,
  libnotify,
  mate-desktop,
  mate-panel,
  polkit,
  upower,
  wirelesstools,
  hicolor-icon-theme,
  wrapGAppsHook3,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mate-applets";
  version = "1.28.1";
  outputs = [
    "out"
    "man"
  ];

  src = fetchurl {
    url = "https://pub.mate-desktop.org/releases/${lib.versions.majorMinor finalAttrs.version}/mate-applets-${finalAttrs.version}.tar.xz";
    sha256 = "pZZxQVJ9xbFy0yKmADwjruwlMWD2ULs2QwoG3a76fi4=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
    gettext
    itstool
=======
<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
    gettext
    itstool
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;

  nativeBuildInputs = [
    gettext
    itstool
    libxml2 # xmllint
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = [
    gettext
    itstool
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    dbus-glib
    gtk3
    gucharmap
    hicolor-icon-theme
    libgtop
    libmateweather
    libnl
    libnotify
    libwnck
    libxml2
    mate-desktop # for org.mate.lockdown
    mate-panel
    polkit
    upower
    wirelesstools
  ];

  configureFlags = [
    "--enable-suid=no"
    "--enable-in-process"
  ];

  env.NIX_CFLAGS_COMPILE = "-I${glib.dev}/include/gio-unix-2.0";

  enableParallelBuilding = true;

  passthru.updateScript = gitUpdater {
    url = "https://github.com/mate-desktop/mate-applets";
    odd-unstable = true;
    rev-prefix = "v";
  };

  meta = {
    description = "Applets for use with the MATE panel";
    mainProgram = "mate-cpufreq-selector";
    homepage = "https://mate-desktop.org";
    license = with lib.licenses; [
      gpl2Plus
      lgpl2Plus
    ];
    platforms = lib.platforms.linux;
    teams = [ lib.teams.mate ];
  };
})
