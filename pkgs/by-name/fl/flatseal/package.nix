{
  lib,
  stdenv,
  appstream,
  dbus,
  desktop-file-utils,
  fetchFromGitHub,
  gjs,
  glib,
  gobject-introspection,
  jasmine-gjs,
  libadwaita,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  webkitgtk_6_0,
  wrapGAppsHook4,
  xvfb-run,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flatseal";
  version = "2.4.1";

  src = fetchFromGitHub {
    owner = "tchx84";
    repo = "Flatseal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0+9gHZ23UyDH+f+Ii02QoxSe/CvQ8uY+D9mScYBT8oQ=";
  };

  patches = [
    # gjs derives the gresource file names from the invocation name, which
    # wrapGAppsHook4 changes to `.com.github.tchx84.Flatseal-wrapped`.
    ./fix-entry-point-name.patch
  ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    desktop-file-utils # for `desktop-file-validate` and `update-desktop-database`
    gjs
    glib # for `glib-compile-resources` and `glib-compile-schemas`
    gobject-introspection # for setup hook populating GI_TYPELIB_PATH
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    appstream
    gjs
    libadwaita
    webkitgtk_6_0
  ];

  nativeCheckInputs = [
    appstream # for `appstreamcli`
    dbus
    jasmine-gjs
    xvfb-run
  ];

  doCheck = true;

  # Xvfb provides the display that GTK needs for the widget tests in the
  # Jasmine suite.
  #
  # dbus-run-session provides the session bus for its mock permission store.
  #
  # `-d` lets each Xvfb pick a free display, which `-a` does not do reliably
  # when meson starts tests in parallel.
  mesonCheckFlags = [
    "--wrapper=xvfb-run -d dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Graphical utility to review and modify permissions of Flatpak applications";
    homepage = "https://github.com/tchx84/Flatseal";
    changelog = "https://github.com/tchx84/Flatseal/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    mainProgram = "com.github.tchx84.Flatseal";
    maintainers = with lib.maintainers; [ ilkecan ];
    platforms = lib.platforms.linux;
  };
})
