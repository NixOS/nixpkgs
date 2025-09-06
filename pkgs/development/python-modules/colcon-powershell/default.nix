{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,
  colcon,
  setuptools,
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

  disabledTests = [
    "flake8"
  ];

  pythonImportsCheck = [
    "colcon_powershell"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/colcon/colcon-powershell/releases/tag/${finalAttrs.src.tag}";
    description = "Extension for colcon-core to provide PowerShell scripts";
    downloadPage = "https://github.com/colcon/colcon-powershell";
    homepage = "http://colcon.readthedocs.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
