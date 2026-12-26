{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  tibs,
  pytest-benchmark,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "bitstring";
  version = "5.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scott-griffiths";
    repo = "bitstring";
    tag = version;
    hash = "sha256-JDHoUmDlRlTJI2Dd3M6QKFjR0LgC5yroRi9QbhSHm7U=";
  };

  pythonRelaxDeps = [ "bitarray" ];

  build-system = [ setuptools ];

  dependencies = [ tibs ];

  nativeCheckInputs = [
    pytest-benchmark
    pytestCheckHook
  ];

  pytestFlags = [
    "--benchmark-disable"
  ];

  disabledTestPaths = [
    "tests/test_bits.py"
    "tests/test_fp8.py"
    "tests/test_mxfp.py"
  ];

  pythonImportsCheck = [ "bitstring" ];

  meta = {
    description = "Module for binary data manipulation";
    homepage = "https://github.com/scott-griffiths/bitstring";
    changelog = "https://github.com/scott-griffiths/bitstring/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ bjornfor ];
  };
}
