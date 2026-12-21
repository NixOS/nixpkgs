{
  lib,
  asyncio-dgram,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "keba-kecontact";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dannerph";
    repo = "keba-kecontact";
    tag = finalAttrs.version;
    hash = "sha256-ydCzDXUGtgipTBB6KwvhWE0N+Go3JmYo7czEZ7FW8ak=";
  };

  build-system = [ hatchling ];

  dependencies = [
    asyncio-dgram
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  # tests were only added in version 3.1.0
  doCheck = false;

  pythonImportsCheck = [ "keba_kecontact" ];

  meta = {
    description = "Python library for controlling KEBA charging stations";
    homepage = "https://github.com/dannerph/keba-kecontact";
    changelog = "https://github.com/dannerph/keba-kecontact/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
