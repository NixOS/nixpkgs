{
  lib,
  aiohttp,
  aioresponses,
  buildPythonPackage,
  deprecated,
  expects,
  fetchFromGitHub,
  hatchling,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-mock,
  pytestCheckHook,
  yarl,
}:

buildPythonPackage rec {
  pname = "aiosyncthing";
  version = "0.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zhulik";
    repo = "aiosyncthing";
    tag = "v${version}";
    hash = "sha256-K8a8d6Pz3GJlnv5T1hRoctQcPDMaD1ogRKN8o9OwZFQ=";
  };

  build-system = [ hatchling ];

  dependencies = [
    aiohttp
    deprecated
    yarl
  ];

  nativeCheckInputs = [
    aioresponses
    expects
    pytestCheckHook
    pytest-cov-stub
    pytest-asyncio
    pytest-mock
  ];

  pytestFlags = [ "--asyncio-mode=auto" ];

  pythonImportsCheck = [ "aiosyncthing" ];

  meta = {
    description = "Python client for the Syncthing REST API";
    homepage = "https://github.com/zhulik/aiosyncthing";
    changelog = "https://github.com/zhulik/aiosyncthing/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
