{
  lib,
  python3,
  fetchPypi,
  wrapGAppsHook3,
  gtk3,
  librsvg,
  libxxf86vm,
  libxrandr,
  libxinerama,
  libxext,
  libxscrnsaver,
  libx11,
  argyllcms,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "displaycal";
  version = "3.10.1";
  pyproject = true;

  src = fetchPypi {
    pname = "displaycal";
    inherit (finalAttrs) version;
    hash = "sha256-6Q/5ZUjssd6Qh9OxbCEhJQDGA1srQPAVM05047uE0KI=";
  };

  nativeBuildInputs = [
    wrapGAppsHook3
    gtk3
  ];

  build-system = with python3.pkgs; [ setuptools_80 ];

  dependencies = with python3.pkgs; [
    build
    certifi
    defusedxml
    wxpython
    dbus-python
    distro
    numpy
    pillow
    psutil
    pychromecast
    pyglet
    pyqtgraph
    pyside6-essentials
    pyyaml
    send2trash
    zeroconf
    qtpy
  ];

  buildInputs = [
    gtk3
    librsvg
    libx11
    libxxf86vm
    libxext
    libxinerama
    libxrandr
    libxscrnsaver
  ];

  # Workaround for eoyilmaz/displaycal-py3#261
  setupPyGlobalFlags = [ "appdata" ];

  doCheck = false; # Tests try to access an X11 session and dbus in weird locations.

  pythonImportsCheck = [ "DisplayCAL" ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=(
      ''${gappsWrapperArgs[@]}
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libxscrnsaver ]}
      --prefix PATH : ${lib.makeBinPath [ argyllcms ]}
      --prefix PYTHONPATH : $PYTHONPATH
    )
  '';

  meta = {
    description = "Display calibration and characterization powered by Argyll CMS (Migrated to Python 3)";
    homepage = "https://github.com/eoyilmaz/displaycal-py3";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ toastal ];
  };
})
