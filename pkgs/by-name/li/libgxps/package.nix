{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  glib,
  gobject-introspection,
  cairo,
  libarchive,
  freetype,
  libjpeg,
  libtiff,
  gnome,
  lcms2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libgxps";
  version = "0.3.2";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/libgxps/${lib.versions.majorMinor finalAttrs.version}/libgxps-${finalAttrs.version}.tar.xz";
    sha256 = "bSeGclajXM+baSU+sqiKMrrKO5fV9O9/guNmf6Q1JRw=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    gobject-introspection
  ];
  buildInputs = [
    glib
    cairo
    freetype
    libjpeg
    libtiff
    lcms2
  ];
  propagatedBuildInputs = [ libarchive ];

  mesonFlags = [
    "-Denable-test=false"
  ]
  ++ lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    "-Ddisable-introspection=true"
  ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "libgxps";
      versionPolicy = "none";
    };
  };

  meta = {
    description = "GObject based library for handling and rendering XPS documents";
    homepage = "https://gitlab.gnome.org/GNOME/libgxps";
    license = lib.licenses.lgpl21Plus;
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "gnome" finalAttrs.version;
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.unix;
  };
})
