{
  lib,
  aiohttp,
  buildPythonPackage,
  hassette,
  hassette-wire,
  pydantic,
  pytest-asyncio,
  pytestCheckHook,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "hassette-client";
  inherit (hassette) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/client";

  build-system = [ uv-build ];

  dependencies = [
    aiohttp
    hassette-wire
    pydantic
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "hassette_client" ];

  meta = {
    description = "Client for the hassette web API";
    homepage = "https://github.com/NodeJSmith/hassette/tree/main/client";
    changelog = "https://github.com/NodeJSmith/hassette/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
