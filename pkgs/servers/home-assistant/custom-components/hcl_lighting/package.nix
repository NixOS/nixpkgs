{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  pytest-asyncio,
  pytest-freezegun,
  pytest-homeassistant-custom-component,
  pytestCheckHook,
}:

buildHomeAssistantComponent rec {
  owner = "Ecronika";
  domain = "hcl_lighting";
  version = "0.9.4";

  src = fetchFromGitHub {
    inherit owner;
    repo = "ha_hcl";
    tag = "v${version}";
    hash = "sha256-Yut3JUkOBeVv0P07ehhW7RCdvM1D0NcQYWaVXi9lBi8=";
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-freezegun
    pytest-homeassistant-custom-component
    pytestCheckHook
  ];

  # The frontend tests drive a browser.
  disabledTestPaths = [ "tests_frontend" ];

  # These tests still assert the pre-2026.11 Home Assistant restore-state and
  # runtime_data behavior; 0.9.4 ships the runtime compatibility shim, but the
  # upstream suite is not updated for HA 2026.11 yet.
  disabledTests = [
    "test_a02_flags_survive_reload_and_restart"
    "test_rm_b37_setup_does_not_wait_for_light_commands"
    "test_a07_timed_scenario_restored"
    "test_rm_t27_scenario_is_restored_once_for_controller_and_select"
    "test_rm_r12_restored_guest_starts_in_auto_with_hcl_off"
    "test_b11_group_loaded_after_startup_is_expanded"
  ];

  meta = {
    changelog = "https://github.com/Ecronika/ha_hcl/releases/tag/v${version}";
    description = "Human Centric Lighting integration";
    homepage = "https://github.com/Ecronika/ha_hcl";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
}
