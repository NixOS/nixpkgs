{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  aiofiles,
  home-assistant,
  pytest-homeassistant-custom-component,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "agittins";
  domain = "bermuda";
  version = "0.8.7";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = finalAttrs.domain;
    tag = "v${finalAttrs.version}";
    hash = "sha256-UY4Cd0yt7yAbsYHr+KsLUan3dJSv80hhEPRmoy+8nO4=";
  };

  postPatch = ''
    substituteInPlace custom_components/bermuda/{const.py,manifest.json} \
      --replace-fail '"0.0.0"' '"${finalAttrs.version}"'
  '';

  dependencies = [
    aiofiles
  ]
  ++ home-assistant.getPackages "private_ble_device" home-assistant.python3Packages;

  nativeCheckInputs = [
    pytest-homeassistant-custom-component
    pytestCheckHook
  ];

  meta = {
    description = "Room-level Bluetooth Low Energy device tracking for Home Assistant";
    homepage = "https://github.com/agittins/bermuda";
    changelog = "https://github.com/agittins/bermuda/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
