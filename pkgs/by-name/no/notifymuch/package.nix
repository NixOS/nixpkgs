{
  lib,
  fetchFromGitHub,
  gobject-introspection,
  libnotify,
  wrapGAppsHook3,
  gtk3,
  python3Packages,
}:

python3Packages.buildPythonApplication {
  pname = "notifymuch";
  version = "0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kspi";
    repo = "notifymuch";
    # https://github.com/kspi/notifymuch/issues/11
    rev = "9d4aaf54599282ce80643b38195ff501120807f0";
    hash = "sha256-ZBqbRmseNQuhd5SbYephTKL+HcXL5W/NLrcOsuPJWtM=";
  };

  build-system = with python3Packages; [ setuptools ];

  propagatedBuildInputs = [
    libnotify
    gtk3
  ];

  dependencies = with python3Packages; [
    notmuch
    pygobject3
  ];

  nativeBuildInputs = [
    gobject-introspection
    wrapGAppsHook3
  ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  strictDeps = false;

  meta = {
    description = "Display desktop notifications for unread mail in a notmuch database";
    mainProgram = "notifymuch";
    homepage = "https://github.com/kspi/notifymuch";
    maintainers = with lib.maintainers; [ arjan-s ];
    license = lib.licenses.gpl3;
  };
}
