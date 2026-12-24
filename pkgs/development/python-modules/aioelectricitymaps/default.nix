{
  lib,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  mashumaro,
  orjson,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  syrupy,
  uv-build,
}:

buildPythonPackage rec {
  pname = "aioelectricitymaps";
  version = "1.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jpbede";
    repo = "aioelectricitymaps";
    tag = "v${version}";
    hash = "sha256-9N99xmCFh9/4PGPeKhbk5zmkHKoRVJSKfSJHcFPcGn8=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build>=0.13.12,<0.14" "uv_build"
  '';

  build-system = [ uv-build ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  dependencies = [
    aiohttp
    mashumaro
    orjson
  ];

  nativeCheckInputs = [
    aiointercept
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    syrupy
  ];

  pythonImportsCheck = [ "aioelectricitymaps" ];

  # https://github.com/jpbede/aioelectricitymaps/pull/415
  pytestFlags = [ "--snapshot-update" ];

  meta = {
    description = "Module for interacting with Electricity maps";
    homepage = "https://github.com/jpbede/aioelectricitymaps";
    changelog = "https://github.com/jpbede/aioelectricitymaps/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
