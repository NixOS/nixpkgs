{
  lib,
  stdenv,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  cryptography,
  httpx2,
  idna,
  anyio,
  fastapi,
  hypothesis,
  prometheus-client,
  pytestCheckHook,
  starlette,
}:

buildPythonPackage rec {
  pname = "lacme";
  version = "1.2.1";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-FPWcjkt/QRS8fwVbd7FjToOl6xHnyZ/2zEiu2VP12Qw=";
  };

  build-system = [ hatchling ];

  dependencies = [
    cryptography
    httpx2
    idna
  ];

  nativeCheckInputs = [
    anyio
    fastapi
    hypothesis
    prometheus-client
    pytestCheckHook
    starlette
  ];

  pythonImportsCheck = [ "lacme" ];

  # Python 3.14 on Darwin crashes in libffi trampoline table allocation when
  # truststore._macos imports ctypes.
  doCheck = !stdenv.hostPlatform.isDarwin;

  meta = {
    description = "A lightweight ACME client for Python";
    homepage = "https://github.com/turnstonelabs/lacme";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
