{
  lib,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  mashumaro,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
  syrupy,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiolibrenms";
  version = "0.0.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mib1185";
    repo = "aiolibrenms";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6YNt42DHPQ+pIX6//avSsAda9W0K4qVE103Zzup1QSM=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools==84.2.1" setuptools
  '';

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    mashumaro
  ];

  nativeCheckInputs = [
    aiointercept
    pytest-asyncio
    pytestCheckHook
    syrupy
  ];

  pythonImportsCheck = [ "aiolibrenms" ];

  meta = {
    description = "Asynchronous library to fetch data from a LibreNMS instance";
    homepage = "https://github.com/mib1185/aiolibrenms";
    changelog = "https://github.com/mib1185/aiolibrenms/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
