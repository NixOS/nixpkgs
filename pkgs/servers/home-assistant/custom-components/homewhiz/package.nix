{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  pytestCheckHook,

  awsiotsdk,
  bleak,
  bleak-retry-connector,
  bidict,
  dacite,
  home-assistant,
  aiousbwatcher,
  serialx,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "home-assistant-HomeWhiz";
  domain = "homewhiz";
  version = "0.5.30";

  src = fetchFromGitHub {
    owner = "home-assistant-HomeWhiz";
    repo = "home-assistant-HomeWhiz";
    tag = finalAttrs.version;
    hash = "sha256-lsaTJ/csxyEa09xwtKn9VepgTkvcnuxie0ZsnFtsdi4=";
  };

  postPatch = ''
    substituteInPlace custom_components/homewhiz/manifest.json \
      --replace-fail '"version": "0.0.0"' '"version": "${finalAttrs.version}"'
  '';

  dependencies = [
    awsiotsdk
    bidict
    bleak
    bleak-retry-connector
    dacite
  ];

  nativeCheckInputs = [
    pytestCheckHook
    home-assistant
    aiousbwatcher
    serialx
  ];

  meta = {
    changelog = "https://github.com/home-assistant-HomeWhiz/home-assistant-HomeWhiz/releases/tag/${finalAttrs.src.tag}";
    description = "Home Assistant custom component for devices that can connect to HomeWhiz mobile app (Beko, Grundig, Arcelik)";
    homepage = "https://github.com/home-assistant-HomeWhiz/home-assistant-HomeWhiz";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rdk31 ];
  };
})
