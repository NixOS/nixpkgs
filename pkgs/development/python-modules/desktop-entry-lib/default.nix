{
  lib,
  buildPythonPackage,
  pytestCheckHook,
  fetchFromCodeberg,
  setuptools,
  jeepney,
  pyfakefs,
  pytest-subtests,
}:

buildPythonPackage rec {
  pname = "desktop-entry-lib";
  version = "5.0";
  pyproject = true;

  # We could use fetchPypi, but then the tests won't run
  src = fetchFromCodeberg {
    owner = "JakobDev";
    repo = "desktop-entry-lib";
    rev = version;
    hash = "sha256-RRob8VFqx/UZrf/dIm9c+mfJm9VK0XCPdvdUnTEm2DQ=";
  };

  nativeBuildInputs = [ setuptools ];

  optional-dependencies = {
    xdg-desktop-portal = [ jeepney ];
  };

  nativeCheckInputs = [
    pytestCheckHook
    jeepney
    pyfakefs
    pytest-subtests
  ];

  # upstream's pytest addopts require pytest-cov and coverage report
  # generation, neither of which is needed to run the test suite
  pytestFlags = [
    "-o"
    "addopts="
    # the pyfakefs-based test_get_command in test_entry.py is deselected
    # here so the plain test_get_command in test_action.py still runs
    "--deselect"
    "tests/test_entry.py::test_get_command"
  ];

  # pyfakefs-based tests terminate the builder in the nix sandbox;
  # they pass outside of it
  disabledTests = [
    "test_get_icon_path"
    "test_load_autostart"
    "test_get_xdg_data_dirs"
  ];

  pythonImportsCheck = [ "desktop_entry_lib" ];

  meta = {
    description = "Allows reading and writing .desktop files according to the Desktop Entry Specification";
    homepage = "https://codeberg.org/JakobDev/desktop-entry-lib";
    changelog = "https://codeberg.org/JakobDev/desktop-entry-lib/releases/tag/${version}";
    license = lib.licenses.bsd2;
  };
}
