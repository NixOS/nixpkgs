{
  stdenv,
  lib,
  fetchurl,
  blueprint-compiler,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook4,
  libgweather,
  geoclue2,
  gettext,
  libxml2,
  gnome,
  fribidi,
  gtk4,
  evolution-data-server-gtk4,
  # https://gitlab.gnome.org/GNOME/gnome-calendar/-/merge_requests/763
  libical_3,
  libsoup_3,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  libadwaita,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gnome-calendar";
  version = "51.0";

  src = fetchurl {
    url = "mirror://gnome/sources/gnome-calendar/${lib.versions.major finalAttrs.version}/gnome-calendar-${finalAttrs.version}.tar.xz";
    hash = "sha256-d8KQRQxAg0OSzeosQEUVYemPQ9Xa6TzZ6RUFGmcI3DA=";
  };

  nativeBuildInputs = [
    blueprint-compiler
    meson
    ninja
    pkg-config
    gettext
    libxml2
    wrapGAppsHook4
  ];

  buildInputs = [
    fribidi
    gtk4
    (evolution-data-server-gtk4.override { libical = libical_3; })
    libical_3
    libsoup_3
    glib
    glib-networking
    libgweather
    geoclue2
    gsettings-desktop-schemas
    libadwaita
  ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "gnome-calendar";
    };
  };

  meta = {
    homepage = "https://apps.gnome.org/Calendar/";
    description = "Simple and beautiful calendar application for GNOME";
    mainProgram = "gnome-calendar";
    teams = [ lib.teams.gnome ];
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
