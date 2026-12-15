{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  wikipedia-api,
  homeassistant,
  pytest-asyncio,
  pytest-cov-stub,
  pytest-freezer,
  pytest-homeassistant,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "skye-harris";
  domain = "llm_intents";
  version = "1.13.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "llm_intents";
    tag = finalAttrs.version;
    hash = "sha256-aY292BcnqySV/nzwLBq66Rkksfk/Ooh7LNtlvi7gARs=";
  };

  dependencies = [
    wikipedia-api
  ];

  nativeCheckInputs = [
    homeassistant
    pytest-asyncio
    pytest-cov-stub
    pytest-freezer
    pytest-homeassistant
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/skye-harris/llm_intents/releases/tag/${finalAttrs.src.tag}";
    description = "Exposes internet search tools for use by LLM-backed Assist in Home Assistant";
    homepage = "https://github.com/skye-harris/llm_intents";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jpds ];
  };
})
