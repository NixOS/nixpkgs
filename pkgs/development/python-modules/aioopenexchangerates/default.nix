{
  lib,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  mashumaro,
  pytest-aiohttp,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  sybil,
}:

buildPythonPackage (finalAttrs: {
  pname = "aioopenexchangerates";
  version = "0.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "MartinHjelmare";
    repo = "aioopenexchangerates";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NgcKWe3l3+JAZNrgydlb/669A9IrkbyIUu6cHk3zPuY=";
  };

  pythonRelaxDeps = [ "pydantic" ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    mashumaro
  ];

  nativeCheckInputs = [
    aiointercept
    pytest-aiohttp
    pytest-cov-stub
    pytestCheckHook
    sybil
  ];

  pythonImportsCheck = [ "aioopenexchangerates" ];

  meta = {
    description = "Library for the Openexchangerates API";
    homepage = "https://github.com/MartinHjelmare/aioopenexchangerates";
    changelog = "https://github.com/MartinHjelmare/aioopenexchangerates/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
