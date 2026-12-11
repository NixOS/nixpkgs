{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  homeassistant,
  pytest-homeassistant-custom-component,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "mtheli";
  domain = "philips_sonicare_ble";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.38.1";
=======
<<<<<<< HEAD
  version = "0.38.1";
=======
  version = "0.38.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.38.2";
=======
  version = "0.38.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "philips_sonicare_ble";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-QOx6HqJ7hrSgs0XV1L8f/u+h0Mmxz8IYdqL9BIq81b4=";
=======
<<<<<<< HEAD
    hash = "sha256-QOx6HqJ7hrSgs0XV1L8f/u+h0Mmxz8IYdqL9BIq81b4=";
=======
    hash = "sha256-nk78svIonb9/UnpVv4leFsFzS9FP5dHFm8zCpBcqHjc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-nk78svIonb9/UnpVv4leFsFzS9FP5dHFm8zCpBcqHjc=";
=======
    hash = "sha256-QOx6HqJ7hrSgs0XV1L8f/u+h0Mmxz8IYdqL9BIq81b4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeCheckInputs = [
    pytest-homeassistant-custom-component
    pytestCheckHook
  ]
  ++ (homeassistant.getPackages "bluetooth" homeassistant.python3Packages);

  meta = {
    changelog = "https://github.com/mtheli/philips_sonicare_ble/releases/tag/${finalAttrs.src.tag}";
    description = "Philips Sonicare BLE integration for Home Assistant";
    longDescription = ''
      This custom component depends on the bluetooth component, example how to setup in NixOS `configuration.nix`:

      ```
      { pkgs, ... }:
      {
        services.home-assistant = {
          customComponents = [ pkgs.home-assistant-custom-components.philips-sonicare-ble ];
          extraComponents = [ "bluetooth" ];
        };
      }
      ```
    '';
    homepage = "https://github.com/mtheli/philips_sonicare_ble";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
})
