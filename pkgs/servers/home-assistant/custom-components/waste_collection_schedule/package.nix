{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  babel,
  beautifulsoup4,
  curl-cffi,
  freezegun,
  gitMinimal,
  holidays,
  homeassistant,
  icalendar,
  icalevents,
  lxml,
  pdfminer-six,
  pycryptodome,
  pypdf,
  pytest-asyncio,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "mampfes";
  domain = "waste_collection_schedule";
  version = "3.0.1";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hacs_waste_collection_schedule";
    tag = "v${finalAttrs.version}";
    hash = "sha256-06UfJRos4/fZ98EfnXXhtFdd+fUX6YY16xIV6lB+AXo=";
  };

  dependencies = [
    babel
    beautifulsoup4
    curl-cffi
    holidays
    icalendar
    icalevents
    lxml
    pdfminer-six
    pycryptodome
    pypdf
  ];

  nativeCheckInputs = [
    freezegun
    gitMinimal
    homeassistant
    pytest-asyncio
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/mampfes/hacs_waste_collection_schedule/releases/tag/${finalAttrs.src.tag}";
    description = "Home Assistant integration framework for (garbage collection) schedules";
    homepage = "https://github.com/mampfes/hacs_waste_collection_schedule";
    maintainers = with lib.maintainers; [ jamiemagee ];
    license = lib.licenses.mit;
  };
})
