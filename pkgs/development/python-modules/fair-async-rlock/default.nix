{
  lib,
  buildPythonPackage,
  fetchPypi,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "fair-async-rlock";
  version = "1.0.7";
  pyproject = true;

  src = fetchPypi {
    pname = "fair_async_rlock";
    inherit (finalAttrs) version;
    hash = "sha256-5GrTJwiUYsfPEaoSozg3agFAlqxClxwabTmKLSatuFI=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "fair_async_rlock" ];

  meta = {
    description = "Fair, reentrant asynchronous read-write lock";
    homepage = "https://github.com/Joshuaalbert/FairAsyncRLock";
    # The classifiers claim Apache-2.0, but the LICENSE file is MIT:
    # https://github.com/Joshuaalbert/FairAsyncRLock/issues/30
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
