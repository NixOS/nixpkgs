{
  lib,
  stdenv,
  fetchFromGitLab,
  intltool,
  meson,
  mesonEmulatorHook,
  ninja,
  pkg-config,
  gtk-doc,
  docbook-xsl-nons,
  docbook_xml_dtd_412,
  glib,
  json-glib,
  libsoup_3,
  libnotify,
  gdk-pixbuf,
  modemmanager,
  avahi,
  glib-networking,
  python3,
  wrapGAppsNoGuiHook,
  gobject-introspection,
  vala,
  withDemoAgent ? false,
  nix-update-script,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "geoclue";
  version = "2.8.2";

  outputs = [
    "out"
    "dev"
    "devdoc"
  ];

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "geoclue";
    repo = "geoclue";
    tag = finalAttrs.version;
    hash = "sha256-fjF0yd3+b+q3gTW2PpPNFE6zQafilj/g9rXWSgs/XGE=";
  };

  patches = [
    ./add-option-for-installation-sysconfdir.patch
    ./fix-sysusers_dir.patch
  ];

  separateDebugInfo = true;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    intltool
    meson
    ninja
    wrapGAppsNoGuiHook
    python3
    vala
    gobject-introspection
    # devdoc
    gtk-doc
    docbook-xsl-nons
    docbook_xml_dtd_412
  ]
  ++ lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    mesonEmulatorHook
  ];

  buildInputs = [
    glib
    json-glib
    libsoup_3
    avahi
  ]
  ++ lib.optionals withDemoAgent [
    libnotify
    gdk-pixbuf
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    modemmanager
  ];

  propagatedBuildInputs = [
    glib
    glib-networking
  ];

  mesonFlags = [
    "-Dsystemd-system-unit-dir=${placeholder "out"}/lib/systemd/system"
    "-Ddemo-agent=${lib.boolToString withDemoAgent}"
    "--sysconfdir=/etc"
    "-Dsysconfdir_install=${placeholder "out"}/etc"
    "-Ddbus-srv-user=geoclue"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "-D3g-source=false"
    "-Dcdma-source=false"
    "-Dmodem-gps-source=false"
    "-Dnmea-source=false"
  ];

  postPatch = ''
    chmod +x demo/install-file.py
    patchShebangs demo/install-file.py
  '';

  passthru = {
    tests = {
      inherit (nixosTests) geoclue2;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    broken = stdenv.hostPlatform.isDarwin && withDemoAgent;
    description = "Geolocation framework and some data providers";
    homepage = "https://gitlab.freedesktop.org/geoclue/geoclue/wikis/home";
    changelog = "https://gitlab.freedesktop.org/geoclue/geoclue/-/blob/${finalAttrs.version}/NEWS";
    maintainers = with lib.maintainers; [
      raskin
      mimame
    ];
    platforms = with lib.platforms; linux ++ darwin;
    license = lib.licenses.lgpl2Plus;
  };
})
