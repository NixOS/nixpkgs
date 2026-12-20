{
  lib,
  aiohttp,
  anyio,
  buildPythonPackage,
  defusedxml,
  fetchFromGitHub,
  meteorjson,
  pytest-cov-stub,
  pytestCheckHook,
  pythonOlder,
  setuptools,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiohpprinter";
  version = "3.9.1";
  pyproject = true;

  disabled = pythonOlder "3.12";

  src = fetchFromGitHub {
    owner = "chemelli74";
    repo = "aiohpprinter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T3zUf23BdfBfE4MnA/u+lX/Q3kLxdUHrKaoGcV5KJCY=";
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
    meteorjson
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
