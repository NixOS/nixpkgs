{
  lib,
  aiohttp,
  aioresponses,
  anyio,
  buildPythonPackage,
  fetchFromGitHub,
  meteorjson,
  pint,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiocomelit";
  version = "3.0.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "chemelli74";
    repo = "aiocomelit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6opsgbIBe7KbZ6GBXcpchYzpN4vwuaFPBraYMdnTHxU=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools>=84.2.1" "setuptools"
  '';

  pythonRelaxDeps = [ "pint" ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    meteorjson
    pint
  ];

  nativeCheckInputs = [
    aioresponses
    anyio
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  pythonImportsCheck = [ "aiocomelit" ];

  meta = {
    description = "Library to control Comelit Simplehome";
    homepage = "https://github.com/chemelli74/aiocomelit";
    changelog = "https://github.com/chemelli74/aiocomelit/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
