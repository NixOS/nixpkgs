{
  lib,
  aiohttp,
  aiomqtt,
  buildPythonPackage,
  certifi,
  fetchFromGitHub,
  meteorjson,
  openssl,
  pytest-cov-stub,
  pytestCheckHook,
  setuptools,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiovitesy";
  version = "1.4.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "chemelli74";
    repo = "aiovitesy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hL7RqXHfhskh8z4gRJSi8tn/9axhDqiDT5oOYs0x4KM=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools>=84.2.1" "setuptools"
  '';

  pythonRelaxDeps = [
    "certifi"
  ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    aiomqtt
    certifi
    meteorjson
    yarl
  ];

  nativeCheckInputs = [
    openssl
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "aiovitesy" ];

  meta = {
    description = "Python library to control Vitesy devices";
    homepage = "https://github.com/chemelli74/aiovitesy";
    changelog = "https://github.com/chemelli74/aiovitesy/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
