{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  fetchpatch,

  # dependencies
  numpy,

  # tests
  aioresponses,
  gitMinimal,
  gitpython,
  home-assistant,
  jsonschema,
  pytest-freezegun,
  pytest-homeassistant,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "bramstroker";
  domain = "powercalc";
  version = "1.27.1";

  src = fetchFromGitHub {
    owner = "bramstroker";
    repo = "homeassistant-powercalc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IuAZ4EdoKYaUcNlLvkGN09e7LvGrXJTKD7tO1hZT0CI=";
  };

  patches = [
    # Resolve area names to IDs for HASSS 2026.12
    (fetchpatch {
      url = "https://github.com/bramstroker/homeassistant-powercalc/commit/f9f906856a53608891a1b06b81ffbc307665e8fb.patch";
      hash = "sha256-BAnFuvWC9is7tXPY8V+/qw5flc+EYbkyD6NOo6tlJQI=";
    })
  ];

  dependencies = [ numpy ];

  nativeCheckInputs = [
    aioresponses
    gitMinimal
    gitpython
    home-assistant
    jsonschema
    pytest-freezegun
    pytest-homeassistant
    pytestCheckHook
  ];

  # Tests share one configuration directory and are not parallel safe
  dontUsePytestXdist = true;

  preCheck = ''
    patchShebangs --build tests/setup.sh
    tests/setup.sh
  '';

  meta = {
    changelog = "https://github.com/bramstroker/homeassistant-powercalc/releases/tag/${finalAttrs.src.tag}";
    description = "Custom Home Assistant component for virtual power sensors";
    homepage = "https://github.com/bramstroker/homeassistant-powercalc";
    maintainers = with lib.maintainers; [ CodedNil ];
    license = lib.licenses.mit;
  };
})
