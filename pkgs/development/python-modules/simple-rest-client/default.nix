{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  httpx,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-httpserver,
  pytestCheckHook,
  python-slugify,
  python-status,
}:

buildPythonPackage rec {
  pname = "simple-rest-client";
  version = "1.2.1";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "allisson";
    repo = "python-simple-rest-client";
    rev = version;
    hash = "sha256-IaLo7nBMIabi4ZjZ4ZLJliCL/dzidaCBCmn0cq7Fzdw=";
  };

  propagatedBuildInputs = [
    httpx
    python-slugify
    python-status
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    pytest-asyncio
    pytest-cov-stub
    pytest-httpserver
    pytestCheckHook
  ];

  postPatch = ''
    substituteInPlace setup.py \
      --replace "pytest-runner" ""
    substituteInPlace requirements-dev.txt \
      --replace "asyncmock" ""
  '';

  disabledTestPaths = [ "tests/test_decorators.py" ];

  pythonImportsCheck = [ "simple_rest_client" ];

  meta = {
    description = "Simple REST client for Python";
    homepage = "https://github.com/allisson/python-simple-rest-client";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
