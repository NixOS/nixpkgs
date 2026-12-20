{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  pytest-cov-stub,
}:

buildPythonPackage (finalAttrs: {
  pname = "tstr";
  version = "0.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ilotoki0804";
    repo = "tstr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vQ+PNbcrBRSskQDRwD++135SEIzbYKHDcy87Qj2oMNg=";
  };

  build-system = [ hatchling ];

  disabledTestPaths = [
    # python added an extra space in repr of Interpolation.expression
    "tests/test_compat.py::TestTString::test_debug_specifier"
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
  ];

  pythonImportsCheck = [ "tstr" ];

  meta = {
    description = "Backports of various template string utilities";
    homepage = "https://github.com/ilotoki0804/tstr";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})
