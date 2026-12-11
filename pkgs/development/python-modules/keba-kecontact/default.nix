{
  lib,
  asyncio-dgram,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  ifaddr,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "keba-kecontact";
  version = "4.3.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dannerph";
    repo = "keba-kecontact";
    tag = finalAttrs.version;
    hash = "sha256-4HPN1MHE3yGSRTguSGagAYMZ5gfBFq5E5KGnYbdngTU=";
  };

  build-system = [ hatchling ];

  dependencies = [
    asyncio-dgram
    ifaddr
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
