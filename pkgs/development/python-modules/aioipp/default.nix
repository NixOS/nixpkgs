{
  lib,
  aiohttp,
  aresponses,
  awesomeversion,
  buildPythonPackage,
  deepmerge,
  fetchFromGitHub,
  poetry-core,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  pythonOlder,
  syrupy,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "aioipp";
  version = "0.22.0";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "brianegge";
    repo = "aioipp";
    tag = finalAttrs.version;
    hash = "sha256-3Y++bQKioPJC8saiIPZLxCQZwcjRO4bJZwPkuPRbe4c=";
  };

  postPatch = ''
    # https://github.com/brianegge/aioipp/pull/111
    substituteInPlace tests/test_tls_errors.py \
      --replace-fail 'if TYPE_CHECKING:' 'if True:'
  '';

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  build-system = [ poetry-core ];

  dependencies = [
    aiohttp
    awesomeversion
    deepmerge
    yarl
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    syrupy
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "pyipp" ];

  meta = {
    description = "Asynchronous Python client for Internet Printing Protocol (IPP)";
    homepage = "https://github.com/brianegge/aioipp";
    changelog = "https://github.com/brianegge/aioipp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
