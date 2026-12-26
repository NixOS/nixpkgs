{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  amshan,
}:

buildHomeAssistantComponent rec {
  owner = "toreamun";
  domain = "amshan";
  version = "2026.12.4";

  src = fetchFromGitHub {
    owner = "toreamun";
    repo = "amshan-homeassistant";
    tag = version;
    hash = "sha256-5tSr+5Rn2MiDPa7ximuvs0LgBtKoEojc5qh1O1eKcwY=";
  };

  dependencies = [
    amshan
  ];

  meta = {
    description = "Home Assistant integration for electricity meters (AMS/HAN/P1)";
    longDescription = ''
      The integration supports both streaming (serial port / TCP/IP) and MQTT
      (Tibber Pulse, energyintelligence.se etc.).
    '';
    homepage = "https://github.com/toreamun/amshan-homeassistant";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bjornfor ];
  };
}
