{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  pypng,
  pyqrcode,
  python-dateutil,
}:

buildHomeAssistantComponent rec {
  owner = "schmittx";
  domain = "eero";
  version = "1.10.0";

  src = fetchFromGitHub {
    owner = "schmittx";
    repo = "home-assistant-eero";
    tag = version;
    hash = "sha256-uZyrpJ6O5MsX5u3cmAChc/gGoZTkgYAx8KfwJX+ftjk=";
  };

  dependencies = [
    pypng
    pyqrcode
    python-dateutil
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
