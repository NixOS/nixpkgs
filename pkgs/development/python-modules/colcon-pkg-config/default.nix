{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  colcon,
  pylint,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  scspell,
  writableTmpDirAsHomeHook,
  flake8,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-pkg-config";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-pkg-config";
    tag = finalAttrs.version;
    hash = "sha256-CCtRZ4hBfF+StTsr9tV+mGCqGhHk7GQ0JWIV4ZaCtN8=";
  };

  build-system = [ setuptools ];

  dependencies = [
    colcon
  ];

  nativeCheckInputs = [
    pylint
    pytest-cov-stub
    pytestCheckHook
    scspell
    writableTmpDirAsHomeHook
    flake8
  ];

  pythonImportsCheck = [
    "colcon_pkg_config"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Extension for colcon-core adding environment variable to find pkg-config files";
    homepage = "http://colcon.readthedocs.io/";
    downloadPage = "https://github.com/colcon/colcon-pkg-config";
    changelog = "https://github.com/colcon/colcon-pkg-config/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
