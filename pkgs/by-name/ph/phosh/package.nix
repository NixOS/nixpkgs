{
  appstream,
  callaudiod,
  dbus,
  dconf,
  docutils,
  evince,
  evolution-data-server,
  feedbackd,
  fetchzip,
  gcr_3,
  gi-docgen,
  glib,
  gmobile,
  gnome,
  gnome-bluetooth,
  gnome-control-center,
  gnome-desktop,
  gnome-session,
  gnome-shell,
  gobject-introspection,
  gtk4,
  lib,
  libadwaita,
  libgudev,
  libhandy,
  libjxl,
  librsvg,
  libsecret,
  libxkbcommon,
  meson,
  modemmanager,
  networkmanager,
  ninja,
  directoryListingUpdater,
  nixosTests,
  pam,
  phoc,
  pipewire,
  pkg-config,
  polkit,
  pulseaudio,
  python3,
  qrcodegen,
  stdenv,
  systemdLibs,
  upower,
  wayland,
  wayland-scanner,
  webp-pixbuf-loader,
  wrapGAppsHook4,
  xvfb-run,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh";
  version = "0.59.0";

  src = fetchzip {
    url = "https://sources.phosh.mobi/releases/phosh/phosh-${finalAttrs.version}.tar.xz";
    hash = "sha256-gt+0va0SbUhbUKc2kWWEpRg1TIHZhw7/q5Z1FcgCEi4=";
  };

  patches = [
    ./phosh-plugin-icon-dir.patch
  ];

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    docutils
    gi-docgen
    libadwaita
    meson
    ninja
    pkg-config
    python3
    wayland-scanner
    wrapGAppsHook4
  ];

  buildInputs = [
    appstream
    callaudiod
    dconf
    evince
    evolution-data-server
    feedbackd
    gcr_3
    gmobile
    gnome-bluetooth
    gnome-control-center
    gnome-desktop
    gnome-session
    gobject-introspection
    gtk4
    libgudev
    libhandy
    libsecret
    libxkbcommon
    modemmanager
    networkmanager
    pam
    phoc
    pipewire
    polkit
    pulseaudio
    qrcodegen
    systemdLibs
    upower
    wayland
  ];

  nativeCheckInputs = [
    dbus
    xvfb-run
  ];

  # Temporarily disabled - Test is broken (SIGABRT)
  doCheck = false;

  mesonFlags = [
    "-Dcompositor=${phoc}/bin/phoc"
    # Save some time building if tests are disabled
    "-Dtests=${lib.boolToString finalAttrs.finalPackage.doCheck}"
    "-Dc_args=-I${glib.dev}/include/gio-unix-2.0/"
    "-Dsearchd=true"
    "-Dbindings-lib=true"
    "-Dgtk_doc=true"
    "-Dman=true"
  ];

  checkPhase = ''
    runHook preCheck
    export NO_AT_BRIDGE=1
    xvfb-run -s '-screen 0 800x600x24' dbus-run-session \
      --config-file=${dbus}/share/dbus-1/session.conf \
      meson test --print-errorlogs
    runHook postCheck
  '';

  postInstall = ''
    # Pull in WebP and JXL support for gnome-backgrounds.
    # In postInstall to run before gappsWrapperArgsHook.
    export GDK_PIXBUF_MODULE_FILE="${
      gnome._gdkPixbufCacheBuilder_DO_NOT_USE {
        extraLoaders = [
          libjxl
          librsvg
          webp-pixbuf-loader
        ];
      }
    }"
  '';

  # Depends on GSettings schemas in gnome-shell
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix XDG_DATA_DIRS : "${glib.getSchemaDataDirPath gnome-shell}"
      --set PHOSH_GNOME_SESSION "${gnome-session}/bin/gnome-session"
    )
  '';

  passthru = {
    providedSessions = [ "phosh" ];
    tests.phosh = nixosTests.phosh;
    updateScript = directoryListingUpdater {
      pname = "phosh";
    };
  };

  meta = {
    description = "Pure Wayland shell for mobile devices";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh";
    changelog = "https://gitlab.gnome.org/World/Phosh/phosh/-/blob/v${finalAttrs.version}/debian/changelog";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      zhaofengli
      armelclo
      ungeskriptet
    ];
    platforms = lib.platforms.linux;
    mainProgram = "phosh-session";
  };
})
