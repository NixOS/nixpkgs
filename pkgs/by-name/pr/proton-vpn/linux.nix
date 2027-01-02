{
  lib,
  meta,
  python3Packages,
  fetchFromGitHub,
  gettext,
  gobject-introspection,
  libappindicator,
  libayatana-appindicator,
  libnotify,
  wrapGAppsHook4,
  writableTmpDirAsHomeHook,
  nix-update-script,
  nixosTests,
  withIndicator ? true,
  withSplitTunneling ? false,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "proton-vpn";
  version = "4.22.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ProtonVPN";
    repo = "proton-vpn-gtk-app";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wLv2gfQDCn7fYjxkJuOlYmrpwaJ6tbssFYdRDLJvGvs=";
  };

  nativeBuildInputs = [
    # Compiles the application's .po translation files
    gettext
    # Needed for the NM namespace
    gobject-introspection
    wrapGAppsHook4
  ];

  buildInputs = [
    libnotify # gir typelib is used
  ]
  ++ lib.optionals withIndicator [
    # Adds AppIndicator3 namespace
    libappindicator
    # Adds AyatanaAppIndicator3 namespace
    libayatana-appindicator
  ];

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies =
    with python3Packages;
    [
      dbus-python
      distro
      packaging
      proton-core
      proton-keyring-linux
      proton-vpn-api-core
      requests
      pycairo
      pygobject3
    ]
    ++ lib.optionals withSplitTunneling [
      proton-vpn-daemon
    ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postInstall = ''
    mkdir -p $out/share/applications

    # Fix the desktop file to correctly identify the wrapped app and show the icon during runtime
    substitute ${finalAttrs.src}/rpmbuild/SOURCES/proton.vpn.app.gtk.desktop $out/share/applications/proton.vpn.app.gtk.desktop \
      --replace-fail "StartupWMClass=protonvpn-app" "StartupWMClass=.protonvpn-app-wrapped"
    install -Dm444 ${finalAttrs.src}/rpmbuild/SOURCES/proton-vpn-logo.svg -t $out/share/icons/hicolor/scalable/apps
  '';

  preCheck = ''
    export XDG_RUNTIME_DIR=$(mktemp -d)
  '';

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ]
  ++ (with python3Packages; [
    pytestCheckHook
    pytest-cov-stub
  ]);

  disabledTestPaths = [
    # Segmentation fault while creating GTK demo screens in a headless build
    "tests/unit/demo"
    # Segmentation fault during widgets tests
    "tests/unit/widgets"
    # Segmentation fault during GObject signal test
    "tests/unit/utils/test_safe_signal_connect.py"
    # Creates GTK widgets and segfaults without a display
    "tests/unit/utils/test_entry.py"
    "tests/unit/utils/test_window.py"
    "tests/unit/test_dark_colour_scheme.py"
  ];

  disabledTests = [
    # Requires a GDK display to register stylesheets.
    "test_high_contrast_toggle"
  ];

  # Python project is called proton-vpn-gtk-app
  dontCheckPythonMetadata = true;

  passthru.updateScript = nix-update-script { };
  passthru.tests.proton-vpn = nixosTests.proton-vpn;

  meta = meta // {
    platforms = lib.platforms.linux;
    mainProgram = "protonvpn-app";
  };
})
