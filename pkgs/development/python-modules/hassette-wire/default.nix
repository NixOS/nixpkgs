{
  lib,
  buildPythonPackage,
  hassette,
  pydantic,
  pytest-asyncio,
  pytestCheckHook,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "hassette-wire";
  inherit (hassette) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/wire";

  build-system = [ uv-build ];

  dependencies = [ pydantic ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "hassette_wire" ];

  meta = {
    description = "Wire types shared between hassette and its client";
    homepage = "https://github.com/NodeJSmith/hassette/tree/main/wire";
    changelog = "https://github.com/NodeJSmith/hassette/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
