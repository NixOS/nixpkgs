{
  stdenv,
  lib,
  fetchurl,
  atk,
  cairo,
  desktop-file-utils,
  evolution-data-server-gtk4,
  gcr_4,
  gettext,
  glib,
  gnome,
  gpgme,
  gtk3,
  gtksourceview4,
  gtkspell3,
  libxml2,
  meson,
  ninja,
  pkg-config,
  sqlite,
  wrapGAppsHook3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "almanah";
  version = "0.13.0";

  src = fetchurl {
    url = "mirror://gnome/sources/almanah/${lib.versions.majorMinor finalAttrs.version}/almanah-${finalAttrs.version}.tar.xz";
    sha256 = "59pf+lkKoL0Mel0wSMdcWC9us71iGmvYyBQ5VXNTrPs=";
  };

  nativeBuildInputs = [
    desktop-file-utils
    gettext
    libxml2 # for xml-stripblanks
    meson
    ninja
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    atk
    cairo
    evolution-data-server-gtk4 # Only need libedataserver, not libedataserverui but avoid GTK 3 variant in the closure.
    gcr_4
    glib
    gpgme
    gtk3
    gtksourceview4
    gtkspell3
    sqlite
  ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "almanah";
      versionPolicy = "none"; # it is quite odd
    };
  };

  meta = {
    description = "Small GTK application to allow to keep a diary of your life";
    mainProgram = "almanah";
    homepage = "https://gitlab.gnome.org/GNOME/almanah";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ jtojnar ];
  };
})
