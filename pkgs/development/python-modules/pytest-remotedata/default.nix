{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatch-vcs,
  hatchling,
  nix-update-script,
  packaging,
  pytest,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytest-remotedata";
  version = "0.4.3";
  pyproject = true;

  src = fetchPypi {
    pname = "pytest_remotedata";
    inherit (finalAttrs) version;
    hash = "sha256-KXFPu+rWyeUD9WHeCGbFjcedFaXLFUgLsrlTYmMlAuQ=";
  };

  __darwinAllowLocalNetworking = true;

  build-system = [
    hatchling
    hatch-vcs
  ];

  buildInputs = [ pytest ];

  dependencies = [ packaging ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTestPaths = [
    # These tests require a network connection
    "tests/test_strict_check.py"
  ];

  pythonImportsCheck = [ "pytest_remotedata" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Pytest plugin for controlling remote data access";
    homepage = "https://github.com/astropy/pytest-remotedata";
    changelog = "https://github.com/astropy/pytest-remotedata/blob/v${finalAttrs.version}/CHANGES.rst";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.smaret ];
  };
})
