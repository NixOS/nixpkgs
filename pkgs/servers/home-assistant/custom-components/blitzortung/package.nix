{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  fetchpatch,
  home-assistant,
  paho-mqtt,
  pytest-homeassistant,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "mrk-its";
  domain = "blitzortung";
  version = "1.9.0";

  src = fetchFromGitHub {
    owner = "mrk-its";
    repo = "homeassistant-blitzortung";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EVERX+cdBN04K2lS04zAfoQz6mElQ1ObyMF9Mi/0d8c=";
  };

  patches = [
    (fetchpatch {
      name = "fix-tests-with-homeassistant-2026.12.patch";
      url = "https://github.com/mrk-its/homeassistant-blitzortung/commit/11819a1ab41c1e1bb58ca4a1f587d9d5ff1831b0.patch";
      includes = [ "tests/test_repairs.py" ];
      hash = "sha256-Y0wHil8OjCQxXPngoId2nzqMe+Oee2klnv9fBH4CY7U=";
    })
  ];

  dependencies = [
    paho-mqtt
  ];

  nativeCheckInputs = [
    home-assistant
    pytest-homeassistant
    pytestCheckHook
  ];

  meta = {
    description = "Custom Component for fetching lightning data from blitzortung.org";
    homepage = "https://github.com/mrk-its/homeassistant-blitzortung";
    changelog = "https://github.com/mrk-its/homeassistant-blitzortung/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
  };
})
