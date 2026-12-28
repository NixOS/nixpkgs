{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  colcon,
  flake8,
  pytestCheckHook,
  scspell,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-top-level-workspace";
  version = "0-unstable-2024-11-22"; # this package has currently no version
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-top-level-workspace";
    rev = "6765772e8a007ed35c0d22983fe2bde8076d2ebc"; # this package has currently no tag
    hash = "sha256-oLV+ySi8nExQpkRdgETYbUz6YJV1an0XvyhfMJd67CI=";
  };

  build-system = [ setuptools ];

  dependencies = [
    colcon
  ];

  nativeCheckInputs = [
    flake8 # flake8 tasts not runnable, but flake8 dependencies are still needed
    pytestCheckHook
    scspell
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "test/" ];

  enabledTests = [ "test" ];

  disabledTests = [
    # Skip the linter tests that require additional dependencies
    "flake8"
  ];

  pythonImportsCheck = [
    "colcon_top_level_workspace"
  ];

  meta = {
    description = "Extension for colcon to support top-level workspace";
    downloadPage = "https://github.com/colcon/colcon-top-level-workspace";
    homepage = "http://colcon.readthedocs.io/";
    changelog = "https://github.com/colcon/colcon-top-level-workspace/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
