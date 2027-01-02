{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  colcon,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
  scspell,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-powershell";
  version = "0.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-powershell";
    tag = finalAttrs.version;
    hash = "sha256-QABGwVslQNw89/fxXC3dmo7MJld5Nf24feUOaHZJDF4=";
  };

  build-system = [ setuptools ];

  dependencies = [
    colcon
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
    scspell
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    "test/test_flake8.py"
  ];

  pythonImportsCheck = [ "colcon_powershell" ];

  meta = {
    description = "Extension for colcon to provide PowerShell scripts";
    homepage = "https://colcon.readthedocs.io";
    downloadPage = "https://github.com/colcon/colcon-powershell";
    changelog = "https://github.com/colcon/colcon-powershell/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
