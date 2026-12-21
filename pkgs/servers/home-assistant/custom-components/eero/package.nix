{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  pypng,
  pyqrcode,
}:

buildHomeAssistantComponent rec {
  owner = "schmittx";
  domain = "eero";
  version = "1.8.1";

  src = fetchFromGitHub {
    owner = "schmittx";
    repo = "home-assistant-eero";
    tag = version;
    hash = "sha256-iAY5ZlJaSZedykIOiRxULbrs+b8iK0pGed3fHbF3b8E=";
  };

  dependencies = [
    pypng
    pyqrcode
  ];

  ignoreVersionRequirement = [
    "pypng"
    "pyqrcode"
  ];

  meta = {
    description = "Custom component to allow control of Eero networks in Home Assistant";
    homepage = "https://github.com/schmittx/home-assistant-eero";
    changelog = "https://github.com/schmittx/home-assistant-eero/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RoGreat ];
  };
}
