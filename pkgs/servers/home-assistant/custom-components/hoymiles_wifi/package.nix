{
  lib,
  fetchFromGitHub,
  pytestCheckHook,
  buildHomeAssistantComponent,
  hoymiles-wifi,
}:

buildHomeAssistantComponent rec {
  owner = "suaveolent";
  domain = "hoymiles_wifi";
  version = "0.6.2";

  src = fetchFromGitHub {
    owner = "suaveolent";
    repo = "ha-hoymiles-wifi";
    tag = "v${version}";
    hash = "sha256-kjHrOUL87ITK3XvX1/vhDlXl0yoK5GrHh6KiBHfJetM=";
  };

  dependencies = [ hoymiles-wifi ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/suaveolent/ha-hoymiles-wifi/releases/tag/${src.tag}";
    description = "Home Assistant custom component for Hoymiles DTUs and the HMS-XXXXW-2T microinverters";
    homepage = "https://github.com/suaveolent/ha-hoymiles-wifi";
    maintainers = with lib.maintainers; [ maximumstock ];
    license = lib.licenses.mit;
  };
}
