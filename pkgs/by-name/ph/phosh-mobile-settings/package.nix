{
  accountsservice,
  appstream,
  cellbroadcastd,
  desktop-file-utils,
  directoryListingUpdater,
  feedbackd,
  fetchurl,
  glib,
  gmobile,
  gnome-desktop,
  gobject-introspection,
  gsound,
  gst_all_1,
  gtk4,
  json-glib,
  lib,
  libadwaita,
  libportal,
  libportal-gtk4,
  libpulseaudio,
  libyaml,
  lm_sensors,
  meson,
  networkmanager,
  ninja,
  nixosTests,
  phoc,
  phosh,
  pkg-config,
  polkit,
  stdenv,
  stevia,
  wayland-protocols,
  wayland-scanner,
  wrapGAppsHook4,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-mobile-settings";
  version = "0.59.0";

  src = fetchurl {
    url = "https://sources.phosh.mobi/releases/phosh-mobile-settings/phosh-mobile-settings-${finalAttrs.version}.tar.xz";
    hash = "sha256-fMmrN++iGPOS87w7Au9iEEnracbv66LLf04jbEq3m4k=";
  };

  patches = [
    ./get-icon-dir-from-pkgconfig.patch
    # https://gitlab.gnome.org/World/Phosh/phosh-mobile-settings/-/merge_requests/419
    ./glib-compile-schemas.patch
  ];

  postPatch = ''
    # TODO: find proper fix for upstream?
    substituteInPlace meson.build \
      --replace-fail \
      "datadir / 'phosh-osk-stevia' / 'layouts.json'" \
      "'/run/current-system/sw/share/phosh-osk-stevia/layouts.json'" \
      --replace-fail \
      "datadir / 'phosh-osk-stevia' / 'completers'" \
      "'/run/current-system/sw/share/phosh-osk-stevia/completers'"

  '';

  strictDeps = true;

  __structuredAttrs = true;

  nativeBuildInputs = [
    appstream
    desktop-file-utils
    gobject-introspection
    meson
    ninja
    phoc
    pkg-config
    wayland-scanner
    wrapGAppsHook4
  ];

  buildInputs = [
    accountsservice
    cellbroadcastd
    feedbackd
    glib
    gmobile
    gnome-desktop
    gsound
    gst_all_1.gst-plugins-base
    gtk4
    json-glib
    libadwaita
    libportal
    libportal-gtk4
    libpulseaudio
    libyaml
    lm_sensors
    networkmanager
    phoc
    phosh
    polkit
    stevia
    wayland-protocols
  ];

  passthru = {
    tests.phosh = nixosTests.phosh;
    updateScript = directoryListingUpdater { };
  };

  meta = {
    description = "Settings app for mobile specific things";
    mainProgram = "phosh-mobile-settings";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh-mobile-settings";
    changelog = "https://gitlab.gnome.org/World/Phosh/phosh-mobile-settings/-/blob/v${finalAttrs.version}/debian/changelog";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      rvl
      armelclo
      ungeskriptet
    ];
    platforms = lib.platforms.linux;
  };
})
