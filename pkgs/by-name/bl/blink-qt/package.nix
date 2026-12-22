{
  lib,
  cacert,
  fetchFromGitHub,
  python3Packages,
  qt6Packages,
  gst_all_1,
  gobject-introspection,
  libnice,
  libvncserver,
  pipewire,
  stdenv,
  wrapGAppsHook3,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "blink-qt";
  version = "7.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AGProjects";
    repo = "blink-qt";
    tag = finalAttrs.version;
    hash = "sha256-qDcxv1wsdYh5QwrB9Qt8s+vN+XRDD6wynWjap3/sGjk=";
  };

  nativeBuildInputs = [
    gobject-introspection
    qt6Packages.wrapQtAppsHook
    wrapGAppsHook3
  ];

  build-system = with python3Packages; [
    setuptools
  ];

  buildInputs = [
    libvncserver
    qt6Packages.qtbase
    qt6Packages.qtpositioning
    qt6Packages.qtsvg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    libnice # libgstnice.so (nicesrc/nicesink)
    pipewire
  ];

  dependencies = with python3Packages; [
    dateutils
    dnspython
    google-auth-oauthlib
    google-api-python-client
    lxml
    lxml-html-clean
    numpy
    pgpy
    pygobject3
    pynacl
    pyqt6
    pyqt6-webengine
    python3-application
    python3-eventlib
    python3-gnutls
    python3-msrplib
    python3-sipsimple
    python3-xcaplib
    python3-otr
    requests
    segno
    sqlobject
    standard-imghdr
    zeroconf
  ];

  dontWrapQtApps = true;
  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=(
      "''${qtWrapperArgs[@]}"
      "''${gappsWrapperArgs[@]}"
    )
  '';

  postFixup = ''
    rm $out/share/blink/tls/ca.crt
    ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/blink/tls/ca.crt
  '';

  pythonImportsCheck = [ "blink" ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
  ];

  disabledTestPaths = [
    # ModuleNotFoundError: No module named 'blink.conference'
    "tests/test_pstn_normalize.py::ConferenceTests::test_conference_domains"

    # AssertionError: Tuples differ: ('✓✓', 'displayed') != ('✔✔', 'displayed')
    "tests/test_messagepane_format.py::DayTests::test_marks"

    # FileNotFoundError: [Errno 2] No such file or directory:
    # '/nix/store/<hash>-python3.14-pytest-9.1.1/lib/python3.14/site-packages/pytest/share/blink/session_info_panel.ui'
    "tests/test_contact_repair.py::NameTests::test_echoed_names"
    "tests/test_contact_repair.py::PlanTests::test_full_plan"
  ];

  meta = {
    description = "Blink SIP Client";
    homepage = "https://icanblink.com";
    downloadPage = "https://github.com/agprojects/blink-qt";
    changelog = "https://github.com/AGProjects/blink-qt/blob/${finalAttrs.src.rev}/debian/changelog";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.ngi ];
    platforms = lib.platforms.unix;
    mainProgram = "blink";
  };
})
