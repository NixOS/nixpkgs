{
  lib,
  stdenv,
  fetchurl,
  glib,
  pkg-config,
  perl,
  gettext,
  gobject-introspection,
  gnome,
  gtk-doc,
  deterministic-uname,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libgtop";
  version = "2.41.5";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/libgtop/${lib.versions.majorMinor finalAttrs.version}/libgtop-${finalAttrs.version}.tar.xz";
    hash = "sha256-4j5YNFyM1NuZE4yk/WjqkDD49o90zKnVqI3UgOXUJII=";
  };

  nativeBuildInputs = [
    # uname output embedded in https://gitlab.gnome.org/GNOME/libgtop/-/blob/master/src/daemon/Makefile.am
    deterministic-uname
    pkg-config
    gtk-doc
    perl
    gettext
    gobject-introspection
  ];

  propagatedBuildInputs = [
    glib
  ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "libgtop";
    };
  };

  meta = {
    description = "Library that reads information about processes and the running system";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.unix;
  };
})
