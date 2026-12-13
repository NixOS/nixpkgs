{
  lib,
  aiohttp,
  anyio,
  buildPythonPackage,
  defusedxml,
  fetchFromGitHub,
  orjson,
  pytest-cov-stub,
  pytestCheckHook,
  pythonOlder,
  setuptools,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiohpprinter";
  version = "3.7.1";
  pyproject = true;

  disabled = pythonOlder "3.12";

  src = fetchFromGitHub {
    owner = "chemelli74";
    repo = "aiohpprinter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-w3OHqXU3qT8qfOgTj9QNrnHAIJ7r20XmCYAm2sGuPk0=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools>=84.2.1" "setuptools"
  '';

  build-system = [
    setuptools
  ];

  dependencies = [
    aiohttp
    defusedxml
    orjson
    yarl
  ];

  nativeCheckInputs = [
    anyio
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "aiohpprinter" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Python library to get information from HP printers";
    homepage = "https://github.com/chemelli74/aiohpprinter";
    changelog = "https://github.com/chemelli74/aiohpprinter/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
