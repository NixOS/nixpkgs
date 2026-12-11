{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  pytest9_0CheckHook,
  pytest-homeassistant-custom-component,
  pydantic,
  mock,
  nix-update-script,
}:
buildHomeAssistantComponent rec {
  owner = "BottlecapDave";
  domain = "octopus_energy";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "19.3.0";
=======
<<<<<<< HEAD
  version = "19.3.0";
=======
  version = "19.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "19.4.0";
=======
  version = "19.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    inherit owner;
    repo = "HomeAssistant-OctopusEnergy";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-tDem310WessztzGNatcrYaEmV7JI1CTfjq1p0VSwLnE=";
=======
<<<<<<< HEAD
    hash = "sha256-tDem310WessztzGNatcrYaEmV7JI1CTfjq1p0VSwLnE=";
=======
    hash = "sha256-Si6ykv3dZOiBm0vqZkyVQo/lxxhWrLjEeQD9Rd95mpo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Si6ykv3dZOiBm0vqZkyVQo/lxxhWrLjEeQD9Rd95mpo=";
=======
    hash = "sha256-tDem310WessztzGNatcrYaEmV7JI1CTfjq1p0VSwLnE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dependencies = [ pydantic ];

  nativeCheckInputs = [
    pytest9_0CheckHook
    pytest-homeassistant-custom-component
    mock
  ];

  pytestFlags = [
    "-Wignore::pytest.PytestRemovedIn9Warning"
  ];

  disabledTestPaths = [
    # Integration tests require a valid Octopus Energy API Key
    # https://github.com/BottlecapDave/HomeAssistant-OctopusEnergy/blob/develop/CONTRIBUTING.md#integration-tests
    "tests/integration"
    "tests/local_integration"

    # These unit tests change Home Assistant's default time zone to Europe/London
    # without restoring it, which fails pytest-homeassistant-custom-component's
    # teardown
    "tests/unit/utils/test_get_off_peak_cost.py::test_when_rates_available_and_bst_then_off_peak_cost_returned"
    "tests/unit/utils/test_dict_to_typed_dict.py::test_when_utc_datetime_is_present_during_bst_then_converted_to_correct_datetime"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      # Ignore pre-release versions ("beta")
      "--version-regex=^v([0-9]+\\.[0-9]+\\.[0-9])$"
    ];
  };

  meta = {
    changelog = "https://github.com/BottlecapDave/HomeAssistant-OctopusEnergy/releases/tag/v${version}";
    description = "Unofficial Home Assistant integration for interacting with Octopus Energy";
    homepage = "https://github.com/BottlecapDave/HomeAssistant-OctopusEnergy";
    maintainers = [ lib.maintainers.matteopacini ];
    license = lib.licenses.mit;
  };

}
