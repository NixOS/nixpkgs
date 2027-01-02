{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  colcon,
  colcon-library-path,
  colcon-test-result,
  packaging,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
  scspell,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-cmake";
  version = "0.2.30";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-cmake";
    tag = finalAttrs.version;
    hash = "sha256-yBTXLxIFWFCPAsn9hDeUCNRpCLw3Dj7WzvTx3pjHi0g=";
  };

  build-system = [ setuptools ];

  dependencies = [
    colcon
    colcon-library-path
    colcon-test-result
    packaging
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

  pythonImportsCheck = [ "colcon_cmake" ];

  meta = {
    description = "Extension for colcon to support CMake packages";
    homepage = "https://colcon.readthedocs.io";
    downloadPage = "https://github.com/colcon/colcon-cmake";
    changelog = "https://github.com/colcon/colcon-cmake/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      amronos
      guelakais
    ];
  };
})
