{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  cbor2,
  crcmod,
  pydantic,
  pyprojectVersionPatchHook,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "smp";
  version = "4.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "JPHutchins";
    repo = "smp";
    tag = version;
    hash = "sha256-rUHRV42tbsCi0gQ0ZU5ArJeo4zPzBHv2uHKf54P5A4s=";
  };

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    cbor2
    crcmod
    pydantic
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "smp"
  ];

  meta = {
    description = "Simple Management Protocol (SMP) for remotely managing MCU firmware";
    homepage = "https://github.com/JPHutchins/smp";
    changelog = "https://github.com/JPHutchins/smp/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
  };
}
