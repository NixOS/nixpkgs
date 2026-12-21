{
  lib,
  python3Packages,
  fetchFromGitHub,
  gsettings-desktop-schemas,
  adwaita-icon-theme,
  wrapGAppsHook3,
  gobject-introspection,
  gdk-pixbuf,
  makeDesktopItem,
  copyDesktopItems,
}:
let
  version = "2.71.0";
in
python3Packages.buildPythonApplication rec {
  inherit version;
  pname = "pyfa";
  pyproject = false;

  src = fetchFromGitHub {
    owner = "pyfa-org";
    repo = "Pyfa";
    tag = "v${version}";
    hash = "sha256-Aty2zvxhNQGX1qmC/fB76uY7XBn35XKtqzJaEyoMeBc=";
  };

  patches = [
    ./dark-theme-wxpython-4.2-compat.patch
    # python-jose is marked insecure (CVE-2026-120459) and has no fixed release
    # https://github.com/pyfa-org/Pyfa/pull/2835
    ./use-pyjwt.patch
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "pyfa";
      exec = "pyfa %U";
      icon = "pyfa";
      desktopName = "pyfa";
      genericName = "Python fitting assistant for Eve Online";
      categories = [ "Game" ];
    })
  ];

  build-system = [ python3Packages.setuptools ];
  dependencies = with python3Packages; [
    wxpython
    logbook
    matplotlib
    python-dateutil
    requests
    sqlalchemy
    cryptography
    markdown2
    packaging
    beautifulsoup4
    pyaml
    roman
    numpy
    pyjwt
    requests-cache
    pygobject3
  ];

  buildInputs = [
    gsettings-desktop-schemas
    adwaita-icon-theme
    gdk-pixbuf
  ];

  dontWrapGApps = true;
  nativeBuildInputs = [
    python3Packages.pyinstaller
    gobject-introspection
    wrapGAppsHook3
    copyDesktopItems
  ];

  #
  # upstream does not include setup.py
  #
  postPatch = ''
    cat > setup.py <<EOF
      from setuptools import setup
      setup(
        name = "pyfa",
        version = "${version}",
        scripts = ["pyfa.py"],
        packages = setuptools.find_packages(),
      )
    EOF
  '';

  configurePhase = ''
    runHook preConfigure

    python3 db_update.py

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    pyinstaller --clean --noconfirm pyfa.spec

    runHook postBuild
  '';

  #
  # pyinstaller builds up dist/pyfa/pyfa binary and
  # dist/pyfa/apps directory with libraries and everything else.
  # creating a symbolic link out in $out/bin to $out/share/pyfa to avoid
  # exposing the innards of pyfa to the rest of the env.
  #
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/share/icons/hicolor/64x64/apps/

    cp -r dist/pyfa $out/share/
    cp imgs/gui/pyfa64.png $out/share/icons/hicolor/64x64/apps/pyfa.png
    ln -sf $out/share/pyfa/pyfa $out/bin/pyfa

    runHook postInstall
  '';

  fixupPhase = ''
    runHook preFixup

    wrapProgramShell $out/share/pyfa/pyfa \
      ''${gappsWrapperArgs[@]} \

    runHook postFixup
  '';

  doCheck = true;

  meta = {
    description = "Python fitting assistant, cross-platform fitting tool for EVE Online";
    homepage = "https://github.com/pyfa-org/Pyfa";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      toasteruwu
      cholli
      paschoal
    ];
    mainProgram = "pyfa";
    platforms = lib.platforms.linux;
  };
}
