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

buildHomeAssistantComponent rec {
  owner = "mampfes";
  domain = "waste_collection_schedule";
  version = "3.0.0";

  src = fetchFromGitHub {
    inherit owner;
    repo = "hacs_waste_collection_schedule";
    tag = "v${version}";
    hash = "sha256-0y49UximepfXCCak29iLTbxH+mJ9OSQtO6yMyRALz9A=";
  };

  postPatch = ''
    # https://github.com/mampfes/hacs_waste_collection_schedule/pull/8898
    substituteInPlace custom_components/waste_collection_schedule/waste_collection_schedule/tls.py \
      --replace-fail 'encoding="ascii"' 'encoding="utf-8"'
  '';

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
    changelog = "https://github.com/mampfes/hacs_waste_collection_schedule/releases/tag/${src.tag}";
    description = "Home Assistant integration framework for (garbage collection) schedules";
    homepage = "https://github.com/mampfes/hacs_waste_collection_schedule";
    maintainers = with lib.maintainers; [ jamiemagee ];
    license = lib.licenses.mit;
  };
}
