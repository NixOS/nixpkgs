{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  cffi,
  srtp,
  openssl,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "pylibsrtp";
  version = "1.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aiortc";
    repo = "pylibsrtp";
    tag = version;
    hash = "sha256-Q3JAiQnEyxS7+5rlEhHYIgo19msWxhB2LNeGlTuLt/Y=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    cffi
  ];

  buildInputs = [
    srtp
    openssl
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [
    "pylibsrtp"
  ];

  meta = {
    description = "Python bindings for libsrtp";
    homepage = "https://github.com/aiortc/pylibsrtp";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ gesperon ];
  };
}
