{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  pytest-asyncio,
  pytest-freezer,
  pytest-homeassistant-custom-component,
  pytestCheckHook,
  syrupy,
}:

buildHomeAssistantComponent rec {
  owner = "sibartlett";
  domain = "solar_illuminance";
  version = "6.1.0";

  src = fetchFromGitHub {
    inherit owner;
    repo = "ha-solar-illuminance";
    tag = "v${version}";
    hash = "sha256-ZKQTEI9lrds8i+m7e6AaAZJo66XH4To39vFH/lbv9tA=";
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-freezer
    pytest-homeassistant-custom-component
    pytestCheckHook
    syrupy
  ];

  disabledTestPaths = [
    # The snapshot predates HA 2026.12's `compat_name` entity registry field.
    "tests/test_entities.py::test_entities"
  ];

  meta = {
    changelog = "https://github.com/sibartlett/ha-solar-illuminance/releases/tag/v${version}";
    description = "Estimate outdoor illuminance from the sun position and weather";
    homepage = "https://github.com/sibartlett/ha-solar-illuminance";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
}
