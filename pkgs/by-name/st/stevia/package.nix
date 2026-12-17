{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  python3,
  wayland-scanner,
  wrapGAppsHook3,
  appstream,
  cmake,
  feedbackd,
  fzf,
  uim,
  glib,
  gmobile,
  gst_all_1,
  gnome-desktop,
  libsoup_3,
  gtk3,
  hunspell,
  json-glib,
  libhandy,
  libxkbcommon,
  systemdLibs,
  directoryListingUpdater,
  dconf,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "stevia";
  version = "0.59.0";

  src = fetchurl {
    url = "https://sources.phosh.mobi/releases/phosh-osk-stevia/phosh-osk-stevia-${finalAttrs.version}.tar.xz";
    hash = "sha256-l/nUAgG6dY9O9s6mnjb+fJvef7lCukMeLNHWRAxkY48=";
  };

  mesonFlags = [
    "-Dgovarnam=disabled" # Isn't packaged as of now
    "-Dc_args=-I${glib.dev}/include/gio-unix-2.0"
    "-Dsystemd_user_unit_dir=${placeholder "out"}/share/systemd/user"
  ];

  postPatch = ''
    patchShebangs --build tools/write-layout-info.py
  '';

  nativeBuildInputs = [
    meson
    cmake
    ninja
    pkg-config
    python3
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    appstream
    feedbackd
    fzf
    glib.dev
    gmobile
    gst_all_1.gstreamer
    gst_all_1.gst-devtools
    gnome-desktop
    gtk3
    hunspell
    libsoup_3
    hunspell
    uim
    json-glib
    libhandy
    libxkbcommon
    systemdLibs
    dconf
  ];

  passthru = {
    updateScript = directoryListingUpdater {
      pname = "phosh-osk-stevia";
    };
  };

  meta = {
    description = "User friendly on screen keyboard for Phosh";
    homepage = "https://gitlab.gnome.org/World/Phosh/stevia";
    changelog = "https://gitlab.gnome.org/World/Phosh/stevia/-/releases/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      ungeskriptet
      armelclo
    ];
    mainProgram = "phosh-osk-stevia";
  };
})
