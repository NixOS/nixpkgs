{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,

  # build-system
  setuptools,
  setuptools-scm,

  # nativeBuildInputs
  pkg-config,
  wayland-scanner,

  # dependencies
  cairocffi,
  dbus-fast,
  iwlib,
  libcst,
  python-mpd2,
  prompt-toolkit,
  psutil,
  pulsectl-asyncio,
  pygobject3,
  pyxdg,
  xcffib,
  extraPackages ? [ ],

  # buildInputs
  cairo,
  libinput,
  libxcb-wm,
  libxkbcommon,
  wayland,
  wlroots,
  # environment & pypaBuildFlags
  libdrm,
  pixman,
  glib,
  pango,
  libxcb-cursor,

  # propagatedBuildInputs
  aiohttp,
  cffi,
  wayland-protocols,

  # checkInputs
  gtk3,
  librsvg,

  # nativeCheckInputs
  addBinToPathHook,
  dbus,
  pytestCheckHook,
  pytest-asyncio,
  pytest-httpbin,
  pytest-rerunfailures,
  pytest-timeout,
  writableTmpDirAsHomeHook,
  anyio,
  gdk-pixbuf,
  gobject-introspection,
  isort,
  wxsvg,
  xorg-server,
  xterm,
  xvfb,

  # passthru.tests
  qtile,
  nixosTests,
}:

buildPythonPackage (finalAttrs: {
  pname = "qtile";
  version = "0.38.0";
  # nixpkgs-update: no auto update
  # should be updated alongside with `qtile-extras`

  pyproject = true;

  disabled = pythonOlder "3.13";

  src = fetchFromGitHub {
    owner = "qtile";
    repo = "qtile";
    tag = "v${finalAttrs.version}";
    hash = "sha256-znmGA7e43CNx+drrq0NdybMRQ6nL9WDKP9UFh5qPfXE=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  nativeBuildInputs = [
    pkg-config
    wayland-scanner
  ];

  env = {
    QTILE_CAIRO_PATH = "${lib.getDev cairo}/include/cairo";
    QTILE_PIXMAN_PATH = "${lib.getDev pixman}/include/pixman-1";
    QTILE_LIBDRM_PATH = "${lib.getDev libdrm}/include/libdrm";
    QTILE_WLROOTS_PATH = "${lib.getDev wlroots}/include/wlroots-${lib.versions.majorMinor wlroots.version}";
  };

  pypaBuildFlags = [
    "--config-setting=backend=wayland"
    "--config-setting=GOBJECT=${lib.getLib glib}/lib/libgobject-2.0.so"
    "--config-setting=PANGO=${lib.getLib pango}/lib/libpango-1.0.so"
    "--config-setting=PANGOCAIRO=${lib.getLib pango}/lib/libpangocairo-1.0.so"
    "--config-setting=XCBCURSOR=${lib.getLib libxcb-cursor}/lib/libxcb-cursor.so"
  ];

  dependencies = extraPackages ++ [
    aiohttp
    (cairocffi.override { withXcffib = true; })
    cffi
    dbus-fast
    iwlib
    libcst
    python-mpd2
    # prompt-toolkit used for qtile repl
    # see https://github.com/qtile/qtile/blob/master/libqtile/scripts/repl.py
    prompt-toolkit
    psutil
    pulsectl-asyncio
    pygobject3
    pyxdg
    xcffib
  ];

  buildInputs = [
    cairo
    libinput
    libxcb-wm
    libxkbcommon
    wayland
    wlroots
  ];

  propagatedBuildInputs = [
    wayland-protocols
  ];

  pythonImportsCheck = [
    "libqtile"
    "libqtile.backend.wayland.core"
    "libqtile.backend.x11.core"
  ];

  checkInputs = [
    gtk3
    librsvg
  ];

  doCheck = false; # The test suite is slow and tends to flaky in hydra jobs

  nativeCheckInputs = [
    addBinToPathHook
    pytestCheckHook
    pytest-asyncio
    pytest-httpbin
    pytest-rerunfailures
    pytest-timeout
    writableTmpDirAsHomeHook
    anyio
    gdk-pixbuf
    gobject-introspection
    isort
    wxsvg
    xorg-server
    xterm
    xvfb
  ];

  pytestFlags = [
    "--reruns=3"
    "--reruns-delay=5"
  ];

  preCheck = ''
    substituteInPlace test/widgets/{conftest,test_bluetooth}.py \
      --replace-fail \
        "subprocess.run(launcher," \
        "subprocess.run([launcher, '--config-file=${dbus}/share/dbus-1/session.conf'],"

    substituteInPlace test/widgets/test_thermal_zone.py \
      --replace-fail "/var/tmp" "$TMPDIR"
  '';

  passthru = {
    providedSessions = [ "qtile" ];
    tests = {
      nixosTestSession = nixosTests.qtile;
      # overridePythonAttrs is not available in finalAttrs.finalPackage
      withCheck = qtile.overridePythonAttrs (_: {
        doCheck = true;
      });
    };
  };

  postInstall = ''
    install -Dm644 resources/qtile.desktop $out/share/xsessions/qtile.desktop
    install -Dm644 resources/qtile-wayland.desktop $out/share/wayland-sessions/qtile.desktop

    substituteInPlace $out/share/xsessions/qtile.desktop \
      --replace-fail "/usr/bin/qtile" "qtile"
  '';

  meta = {
    homepage = "https://qtile.org/";
    license = lib.licenses.mit;
    description = "Small, flexible, scriptable tiling window manager written in Python";
    changelog = "https://github.com/qtile/qtile/blob/v${finalAttrs.version}/CHANGELOG";
    mainProgram = "qtile";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      sigmanificient
    ];
  };
})
