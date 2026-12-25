{
  buildPythonPackage,
  fetchFromGitHub,
  httpx,
  lib,
  pdm-backend,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
  starlette,
}:

buildPythonPackage (finalAttrs: {
  pname = "baize";
  version = "0.24.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "abersheeran";
    repo = "baize";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7K94mrU/OrQOF0UOTeuOUmIDo7k6lzNXT6pEV4EV8w4=";
  };

  build-system = [
    pdm-backend
    setuptools
  ];

  pythonImportsCheck = [ "baize" ];

  nativeCheckInputs = [
    httpx
    pytest-asyncio
    pytestCheckHook
    starlette
  ];

  meta = {
    description = "Powerful and exquisite WSGI/ASGI framework/toolkit";
    homepage = "https://github.com/abersheeran/baize";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      dotlambda
      bot-wxt1221
    ];
  };
})
