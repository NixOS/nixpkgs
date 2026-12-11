{
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  freezegun,
  lib,
  pillow,
  poetry-core,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  shapely,
  syrupy,
}:

buildPythonPackage (finalAttrs: {
  pname = "pysmhi";
  version = "3.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gjohansson-ST";
    repo = "pysmhi";
    tag = finalAttrs.version;
    hash = "sha256-es+FA5rCOu8zTDnoyAY8zFCuogcKs8nDL2tqJR4xgR8=";
  };

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ poetry-core ];

  dependencies = [
    aiohttp
    pillow
    shapely
  ];

  pythonImportsCheck = [ "pysmhi" ];

  nativeCheckInputs = [
    aiointercept
    freezegun
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    syrupy
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    changelog = "https://github.com/gjohansson-ST/pysmhi/releases/tag/${finalAttrs.src.tag}";
    description = "Retrieve open data from SMHI api";
    homepage = "https://github.com/gjohansson-ST/pysmhi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
