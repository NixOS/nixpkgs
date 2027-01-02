{
  lib,
  aiohttp,
  aresponses,
  buildPythonPackage,
  fetchFromGitHub,
  uv-build,
  pyprojectVersionPatchHook,
  pytest-asyncio_0,
  pytest-cov-stub,
  pytest9_1CheckHook,
  syrupy,
  tzdata,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "eiswarnung";
  version = "3.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "klaasnicolaas";
    repo = "python-eiswarnung";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sdUVt3CF7XAkdvcgv0I4m4Ug1E6PT0zNUssCDHsodfQ=";
  };

  __darwinAllowLocalNetworking = true;

  pythonRelaxBuildSystem = true;

  build-system = [ uv-build ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  dependencies = [
    aiohttp
    tzdata
    yarl
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio_0
    pytest-cov-stub
    pytest9_1CheckHook
    syrupy
  ];

  pythonImportsCheck = [ "eiswarnung" ];

  meta = {
    description = "Module for getting Eiswarnung API forecasts";
    homepage = "https://github.com/klaasnicolaas/python-eiswarnung";
    changelog = "https://github.com/klaasnicolaas/python-eiswarnung/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
