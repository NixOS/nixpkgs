{
  lib,
  aiohttp,
  aresponses,
  awesomeversion,
  buildPythonPackage,
  cachetools,
  fetchFromGitHub,
  poetry-core,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytest9_1CheckHook,
  python-backoff,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-technove";
  version = "2.1.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Moustachauve";
    repo = "pytechnove";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8POreYBoGBKBsN+4EA7wenj90hKgqgFi1sfMp3S4/7Q=";
  };

  build-system = [ poetry-core ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  dependencies = [
    aiohttp
    awesomeversion
    python-backoff
    cachetools
    yarl
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytest-cov-stub
    pytest9_1CheckHook
  ];

  pythonImportsCheck = [ "technove" ];

  meta = {
    description = "Python library to interact with TechnoVE local device API";
    homepage = "https://github.com/Moustachauve/pytechnove";
    changelog = "https://github.com/Moustachauve/pytechnove/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
