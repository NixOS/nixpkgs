{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  rapidfuzz,
  # Test dependencies
  pytest9_1CheckHook,
  pytest-asyncio,
  pyyaml,
  voluptuous,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "charludo";
  domain = "closest_intent";
  version = "0.5.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-closest-intent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EqaUktFuEYCp8B7BW9Zd3lChp9QF/x/uRE2CIbN5eqw=";
  };

  dependencies = [
    rapidfuzz
  ];

  nativeCheckInputs = [
    pytest9_1CheckHook
    pytest-asyncio
    pyyaml
    voluptuous
  ];

  meta = {
    changelog = "https://github.com/charludo/hass-closest-intent/releases/tag/${finalAttrs.src.tag}";
    description = "Fuzzy intent matcher for Home Assistant; garbled STT output in, actual intent out";
    homepage = "https://github.com/charludo/hass-closest-intent";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      charludo
      jpds
    ];
  };
})
