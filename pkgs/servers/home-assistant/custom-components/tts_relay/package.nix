{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  ffmpeg-headless,
  # Test dependencies
  home-assistant,
  pytestCheckHook,
  pytest-asyncio,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "charludo";
  domain = "tts_relay";
  version = "0.2.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-tts-relay";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ntp6EdIEyT/xAO6dg8yiDKWS0Smayag8rhM4Go/IPy8=";
  };

  nativeCheckInputs = [
    ffmpeg-headless
    home-assistant
    pytestCheckHook
    pytest-asyncio
  ];

  env.PYTHONSAFEPATH = 1;

  meta = {
    changelog = "https://github.com/charludo/hass-tts-relay/releases/tag/${finalAttrs.src.tag}";
    description = "Relay voice replies and announcements of one or more satellites to a media player";
    homepage = "https://github.com/charludo/hass-tts-relay";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ charludo ];
  };
})
