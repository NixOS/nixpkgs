{
  lib,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytest-asyncio,
  pytest-cov-stub,
  pytest9_1CheckHook,
  syrupy,
  yarl,
}:

buildPythonPackage {
  pname = "aiowaqi";
  version = "3.1.0-unstable-2026-12-11";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "joostlek";
    repo = "python-waqi";
    rev = "5701884326b51e7c1796255cf5d32e3fbeacbd8c";
    hash = "sha256-iaAhtYzhHYFTGPAa0GqSUJ+FMKl1ibK+WvygE+O0y3g=";
  };

  build-system = [ hatchling ];

  dependencies = [
    aiohttp
    yarl
  ];

  nativeCheckInputs = [
    aiointercept
    pytest-asyncio
    pytest-cov-stub
    pytest9_1CheckHook
    syrupy
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "aiowaqi" ];

  meta = {
    description = "Module to interact with the WAQI API";
    homepage = "https://github.com/joostlek/python-waqi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
