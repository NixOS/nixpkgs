{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  fmd-api,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-homeassistant-custom-component,
  pytestCheckHook,
}:
buildHomeAssistantComponent (finalAttrs: {
  owner = "devinslick";
  domain = "fmd";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "devinslick";
    repo = "home-assistant-fmd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b+8PZuZBHI/La7YNse7tFdVK1g6WTCdKJttefVp+ru0=";
  };

  dependencies = [ fmd-api ];

  ignoreVersionRequirement = [ "fmd-api" ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-cov-stub
    pytest-homeassistant-custom-component
    pytestCheckHook
  ];

  meta = {
    description = "Home Assistant integration for managing devices on FMD (Find My Device) servers";
    homepage = "https://github.com/devinslick/home-assistant-fmd";
    changelog = "https://github.com/devinslick/home-assistant-fmd/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kilyanni ];
  };
})
