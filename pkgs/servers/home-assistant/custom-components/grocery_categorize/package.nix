{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  rapidfuzz,
  # Test dependencies
  home-assistant,
  home-assistant-frontend,
  ical,
  pytestCheckHook,
  pytest-asyncio,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "charludo";
  domain = "grocery_categorize";
  version = "0.1.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-grocery-categorize";
    tag = "v${finalAttrs.version}";
    hash = "sha256-B53DcHjgvzCahr37b5J0FoYP0w8XXm8N/+tKGPTCrBQ=";
  };

  dependencies = [
    rapidfuzz
  ];

  ignoreVersionRequirement = [
    "rapidfuzz"
  ];

  nativeCheckInputs = [
    home-assistant
    home-assistant-frontend
    ical
    pytestCheckHook
    pytest-asyncio
  ];

  env.PYTHONSAFEPATH = 1;

  meta = {
    changelog = "https://github.com/charludo/hass-grocery-categorize/releases/tag/${finalAttrs.src.tag}";
    description = "Sort a shopping list into supermarket sections, per store";
    homepage = "https://github.com/charludo/hass-grocery-categorize";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ charludo ];
  };
})
