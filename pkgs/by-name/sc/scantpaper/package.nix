{
  lib,
  python3,
  fetchFromGitHub,
  wrapGAppsHook4,

  # libs
  gobject-introspection,
  unpaper,
  djvulibre,
  libtiff,
  qpdf,
  imagemagick,
  jbig2enc,
  poppler-utils,
  ghostscript_headless,
  xdg-utils,

  # tests
  appstream,
  dejavu_fonts,
  writableTmpDirAsHomeHook,
  xvfb,
  imagemagickBig,
  tesseract,
  adwaita-icon-theme,
  glibcLocales,
}:

let
  runtimeExecDeps = [
    unpaper
    tesseract
    djvulibre
    libtiff
    qpdf
    ghostscript_headless
    imagemagick
    jbig2enc
    poppler-utils
    xdg-utils
  ];

  testLocales = glibcLocales.override {
    allLocales = false;
    locales = [ "de_DE.UTF-8/UTF-8" ];
  };

in
python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "scantpaper";
  version = "4.0.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "carygravel";
    repo = "scantpaper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZJSl2W8tDu/SPfiyptt9WCqyndxJeiVk91/E16h98Zw=";
  };

  dontWrapGApps = true;
  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postPatch = ''
    # scantpaper hardcodes `/usr/share/fonts/` in a few places.
    # Patching it works, but is annoying as they keep adding new tests with that.
    # We've asked upstream for help with this here: <https://github.com/carygravel/scantpaper/issues/112>.
    substituteInPlace src/scantpaper/tests/test_conftest_helpers.py \
      --replace-fail "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf" "${dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf"
    substituteInPlace src/scantpaper/tests/test_1111_save_pdf.py \
      --replace-fail "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf" "${dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf"
  '';

  build-system = with python3.pkgs; [
    setuptools
  ];

  dependencies = with python3.pkgs; [
    img2pdf
    ocrmypdf
    pikepdf
    pillow
    pycairo
    pygobject3
    python-iso639
    python-sane
    tesserocr
    typing-extensions
  ];

  nativeBuildInputs = [
    wrapGAppsHook4
    gobject-introspection
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    # Skip the dev tests, they test things like agentic coding infrastructure,
    # coverage, formatting, and type checking, none of which we want to test
    # in nixpkgs. We only want to test the functionality of a package, which is
    # covered by the other tests.
    "dev/tests"
    # More agentic stuff. Brings in more dependencies,
    # not worth testing.
    "src/scantpaper/tests/test_openspec_specs.py"
    # These tests stomp on the PYTHONPATH [0], and thus aren't able to find any dependencies.
    # This presumably works upstream because they discover their dependencies because they're
    # in a virtual environment. Not sure if they'd be interested in hearing about nixpkgs's quirks here.
    # Just skip this test file. These tests are pretty meta: they're not testing anything about
    # scantpaper, they're confirming that the fail-on-skip feature works.
    # Ideally that would live in a separate project.
    # [0]: https://github.com/carygravel/scantpaper/blob/v4.0.5/src/scantpaper/tests/test_fail_on_skip.py#L413
    "src/scantpaper/tests/test_fail_on_skip.py"
  ];

  nativeCheckInputs =
    (with python3.pkgs; [
      polib
      pytestCheckHook
      pytest-cov-stub
      pytest-mock
      pytest-xvfb
      pytest-timeout
      tomli
    ])
    ++ [
      xvfb
      imagemagickBig # "big" version needed for text rendering in tests
      appstream # Provides `appstreamcli` used by `test_appstream_validate`.
    ]
    ++ runtimeExecDeps;

  pytestFlags = [
    # By default, scantpaper skips some tests that it can tell won't run in the
    # current environment. We'd rather run all the tests! This knob ensures we do.
    "--fail-on-skip"
  ];

  preInstallCheck = ''
    # Some tests exercise gtk code that expects to find the relevant gsettings schemas.
    # This is a simplified version of what wrapGAppsHook4 does. There's no good way to compose
    # that with pytestCheckHook, though.
    export XDG_DATA_DIRS=$GSETTINGS_SCHEMAS_PATH:$XDG_DATA_DIRS

    export XDG_DATA_DIRS=${adwaita-icon-theme}/share:$XDG_DATA_DIRS

    # Some tests exercise comma-decimal number handling in de_DE locale
    export LOCALE_ARCHIVE=${testLocales}/lib/locale/locale-archive
  '';

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath runtimeExecDeps)
  ];

  postInstall = ''
    install -Dm644 \
      src/scantpaper/icons/hicolor/scalable/apps/scantpaper.svg \
      $out/share/icons/hicolor/scalable/apps/scantpaper.svg

    install -Dm444 \
      org.scantpaper.desktop \
      $out/share/applications/org.scantpaper.desktop

    install -Dm644 org.scantpaper.desktop.metainfo.xml -t $out/share/metainfo
  '';

  meta = {
    changelog = "https://github.com/carygravel/scantpaper/blob/${finalAttrs.src.tag}/changelog.md";
    description = "GUI to produce PDFs or DjVus from scanned documents";
    homepage = "https://github.com/carygravel/scantpaper";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ jfly ];
    platforms = lib.platforms.linux;
    mainProgram = "scantpaper";
  };
})
