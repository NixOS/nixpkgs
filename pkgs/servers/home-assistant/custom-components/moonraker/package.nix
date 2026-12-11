{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  home-assistant,
  pytestCheckHook,
  pytest-cov-stub,
  pytest-homeassistant,
  homeassistant,

  # dependency
  moonraker-api,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "marcolivierarsenault";
  domain = "moonraker";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.14.0";
=======
<<<<<<< HEAD
  version = "1.14.0";
=======
  version = "1.15.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.15.0";
=======
  version = "1.14.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "marcolivierarsenault";
    repo = "moonraker-home-assistant";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-6UvTQx5pjq/99I0ptw4chQlMqQZwo0xpD2Mc0L077eI=";
=======
<<<<<<< HEAD
    hash = "sha256-6UvTQx5pjq/99I0ptw4chQlMqQZwo0xpD2Mc0L077eI=";
=======
    hash = "sha256-W1OrU0B2RCz+3dGWuXRpK3EaTmwq3cnFoUSNOO7YgQo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-W1OrU0B2RCz+3dGWuXRpK3EaTmwq3cnFoUSNOO7YgQo=";
=======
    hash = "sha256-6UvTQx5pjq/99I0ptw4chQlMqQZwo0xpD2Mc0L077eI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dependencies = [
    moonraker-api
  ];

  nativeCheckInputs = [
    homeassistant
    pytest-homeassistant
    pytest-cov-stub
    pytestCheckHook
  ]
  ++ home-assistant.getPackages "camera" home-assistant.python3Packages;

  meta = {
    changelog = "https://github.com/marcolivierarsenault/moonraker-home-assistant/releases/tag/${finalAttrs.src.tag}";
    description = "Custom integration for Moonraker and Klipper in Home Assistant";
    homepage = "https://github.com/marcolivierarsenault/moonraker-home-assistant";
    maintainers = with lib.maintainers; [ _9R ];
    license = lib.licenses.mit;
  };
})
