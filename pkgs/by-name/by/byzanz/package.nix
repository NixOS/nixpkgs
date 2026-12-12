{
  lib,
  stdenv,
  fetchgit,
  wrapGAppsHook3,
  cairo,
  gettext,
  glib,
  gnome-common,
  gst_all_1,
  gtk3,
  intltool,
  libtool,
  pkg-config,
  which,
  libxdamage,
  xwininfo,
}:

stdenv.mkDerivation {
  pname = "byzanz";
  version = "0.2.1-unstable-2016-03-12";

  src = fetchgit {
    url = "https://gitlab.gnome.org/Archive/byzanz";
    rev = "81235d235d12c9687897f7fc6ec0de1feaed6623";
    hash = "sha256-3DUwXCPBAmeCRlDkiPUgwNyBa6bCvC/TLguMCK3bo4E=";
  };

  patches = [
    ./add-amflags.patch
    ./gettext-0.25.patch
  ];

  preBuild = ''
    ./autogen.sh --prefix=$out
  '';

  env.NIX_CFLAGS_COMPILE = builtins.concatStringsSep " " [
    "-Wno-error=deprecated-declarations"
    "-Wno-error=incompatible-pointer-types"
    "-Wno-error=discarded-qualifiers"
  ];

  preAutoreconf = ''
    # error: possibly undefined macro: AM_NLS
    cp ${gettext}/share/gettext/m4/nls.m4 macros/
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    intltool
    which
    gnome-common
    glib # glib-gettextize and its m4 macros for autogen.sh
    libtool
    wrapGAppsHook3
  ];
  buildInputs = [
    glib
    cairo
    gtk3
    xwininfo
    libxdamage
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-bad
    gst-plugins-good
    gst-plugins-ugly
    gst-libav
  ]);

  meta = {
    description = "Tool to record a running X desktop to an animation suitable for presentation in a web browser";
    homepage = "https://gitlab.gnome.org/Archive/byzanz";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ bot-wxt1221 ];
  };
}
