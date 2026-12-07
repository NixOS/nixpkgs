{
  lib,
  fetchFromGitHub,
  fetchpatch,
  gtk3,
  gettext,
  json_c,
  lcms2,
  libpng,
  librsvg,
  gobject-introspection,
  libmypaint,
  hicolor-icon-theme,
  mypaint-brushes,
  gdk-pixbuf,
  pkg-config,
  python3,
  swig,
  wrapGAppsHook3,
}:

let
  inherit (python3.pkgs)
    pycairo
    pygobject3
    numpy
    buildPythonApplication
    ;
in
buildPythonApplication (finalAttrs: {
  pname = "mypaint";
  # Use unstable for the following fixes:
  # Fix setuptools issue: https://github.com/mypaint/mypaint/pull/1183
  # Fix Python 3.11 compatibility: https://github.com/mypaint/mypaint/pull/1193
  # Fix drag-n-drop file opening: https://github.com/mypaint/mypaint/commit/66b2ba98bd953afa73d0d6ac71040b14a4ea266b
  # Fix crash with locked layer, Fix crash with hcy wheel masking: https://github.com/mypaint/mypaint/pull/1235
  # Fix numpy deprecation: https://github.com/mypaint/mypaint/pull/1259, https://github.com/mypaint/mypaint/pull/1300
  # Fix startup with PyGObject >= 3.51: https://github.com/mypaint/mypaint/pull/1252
  # Fix compatibility with SWIG >= 4.5: https://github.com/mypaint/mypaint/pull/1331
  version = "2.0.1-unstable-2026-09-13";
  pyproject = false;

  src = fetchFromGitHub {
    owner = "mypaint";
    repo = "mypaint";
    rev = "eeca0701021b7be2cd0fd9f773209c12a22c34ac";
    hash = "sha256-GE8YjjUP34Bwm56k5a+gxoIJIgaCNZMuwbT9LRL1YLQ=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    gettext
    pkg-config
    swig
    wrapGAppsHook3
    gobject-introspection # for setup hook
    hicolor-icon-theme # fór setup hook
    python3.pkgs.setuptools
  ];

  buildInputs = [
    gtk3
    gdk-pixbuf
    libmypaint
    mypaint-brushes
    json_c
    lcms2
    libpng
    librsvg
    pycairo
    pygobject3

    # Mypaint checks for a presence of this theme scaffold and crashes when not present.
    hicolor-icon-theme
  ];

  propagatedBuildInputs = [
    numpy
    pycairo
    pygobject3
  ];

  nativeCheckInputs = [
    gtk3
  ];

  buildPhase = ''
    runHook preBuild

    ${python3.interpreter} setup.py build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    ${python3.interpreter} setup.py managed_install --prefix=$out

    runHook postInstall
  '';

  # tests require unmaintained and removed nose, it should switch to pytest
  # https://github.com/mypaint/mypaint/issues/1191
  doCheck = false;

  checkPhase = ''
    runHook preCheck

    HOME=$TEMPDIR ${python3.interpreter} setup.py test

    runHook postCheck
  '';

  postInstall = ''
    substituteInPlace $out/share/thumbnailers/mypaint-ora.thumbnailer \
      --replace-fail "TryExec=mypaint-ora-thumbnailer" "TryExec=$out/bin/mypaint-ora-thumbnailer" \
      --replace-fail "Exec=mypaint-ora-thumbnailer" "Exec=$out/bin/mypaint-ora-thumbnailer"
  '';

  meta = {
    description = "Graphics application for digital painters";
    homepage = "http://mypaint.org/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ jtojnar ];
  };
})
