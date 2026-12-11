{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  json-timeseries,
  home-assistant,
  openplantbook-sdk,
  pytest-freezer,
  pytest-homeassistant,
  pytestCheckHook,
}:

buildHomeAssistantComponent rec {
  owner = "olen";
  domain = "openplantbook";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2026.12.0";
=======
<<<<<<< HEAD
  version = "2026.12.0";
=======
  version = "2026.12.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2026.12.1";
=======
  version = "2026.12.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    inherit owner;
    repo = "home-assistant-openplantbook";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Aaxb6N8U9YLrPi/BeoHl7G4JyMAucZbUf1sYIKxtsog=";
=======
<<<<<<< HEAD
    hash = "sha256-Aaxb6N8U9YLrPi/BeoHl7G4JyMAucZbUf1sYIKxtsog=";
=======
    hash = "sha256-BZcXLtnz/cbeUFu0H3J0/JTP0sAzToiaOybtVGlm5xY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-BZcXLtnz/cbeUFu0H3J0/JTP0sAzToiaOybtVGlm5xY=";
=======
    hash = "sha256-Aaxb6N8U9YLrPi/BeoHl7G4JyMAucZbUf1sYIKxtsog=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dependencies = [
    json-timeseries
    openplantbook-sdk
  ];

  nativeCheckInputs = [
    home-assistant
    pytest-freezer
    pytest-homeassistant
    pytestCheckHook
  ];

  meta = {
    description = "Integration to search and fetch data from Openplantbook.io";
    homepage = "https://github.com/Olen/home-assistant-openplantbook";
    changelog = "https://github.com/Olen/home-assistant-openplantbook/releases/tag/${src.tag}";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.gpl3Only;
  };
}
