{
  buildHomeAssistantComponent,
  fetchFromGitHub,
  home-assistant,
  lib,

  # dependencies
  mypyllant,
  voluptuous,

  # tests
  aioresponses,
  polyfactory,
  pytest-cov-stub,
  pytest-homeassistant,
  pytest-xdist,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "signalkraft";
  domain = "mypyllant";
  version = "0.9.28";

  src = fetchFromGitHub {
    owner = "signalkraft";
    repo = "mypyllant-component";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IO+KJtUGEF4cDUVyMoo5j/26qoQ/ff7IJ23Il9FilbI=";
  };

  dependencies = [
    mypyllant
    voluptuous
  ];

  nativeCheckInputs = [
    aioresponses
    home-assistant
    polyfactory
    pytest-cov-stub
    pytest-homeassistant
    pytest-xdist
    pytestCheckHook
  ];

  meta = {
    description = "Unofficial Home Assistant integration for interacting with myVAILLANT";
    changelog = "https://github.com/signalkraft/mypyllant-component/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/signalkraft/mypyllant-component";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ urbas ];
  };
})
