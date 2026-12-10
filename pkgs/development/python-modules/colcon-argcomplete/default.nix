{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  colcon,
  setuptools,
  argcomplete,
  flake8,
  pytestCheckHook,
  pytest-cov-stub,
  scspell,
  writableTmpDirAsHomeHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "colcon-argcomplete";
  version = "0.3.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-argcomplete";
    tag = finalAttrs.version;
    hash = "sha256-A6ia9OVZa+DwChVwCmkjvDtUloiFQyqtmhlaApbD7iI=";
  };

  patches = [
    # pkg_resources was removed in setuptools >= 82
    ./no-pkg-resources.patch
  ];

  build-system = [ setuptools ];

  dependencies = [
    colcon
    argcomplete
  ];

  nativeCheckInputs = [
    flake8
    pytestCheckHook
    pytest-cov-stub
    scspell
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "test/" ];

  enabledTests = [ "test" ];

  disabledTests = [
    # Fails with newer flake8 rules
    "flake8"
  ];

  pythonImportsCheck = [
    "colcon_argcomplete"
  ];

  meta = {
    description = "Extension for colcon-core to provide command line completion using argcomplete";
    homepage = "https://colcon.readthedocs.io/en/released/";
    downloadPage = "https://github.com/colcon/colcon-argcomplete";
    changelog = "https://github.com/colcon/colcon-argcomplete/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
