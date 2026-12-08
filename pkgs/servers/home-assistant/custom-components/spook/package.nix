{
  lib,
  buildHomeAssistantComponent,
  cronsim,
  fetchFromGitHub,
  home-assistant,
  pytest-cov-stub,
  pytest-freezer,
  pytest-homeassistant,
  pytestCheckHook,
}:
buildHomeAssistantComponent (finalAttrs: {
  owner = "frenck";
  domain = "spook";
  version = "5.12.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = finalAttrs.domain;
    tag = "v${finalAttrs.version}";
    hash = "sha256-hQ0yfPUNoWMYL0gGuyqesH0YP4AvMHR8jhWgBJZpt8Q=";
  };

  patches = [
    ./remove-sub-integration-symlink-hack.patch
  ];

  postPatch = ''
    substituteInPlace custom_components/spook/manifest.json \
      --replace-fail '"version": "0.0.0"' '"version": "${finalAttrs.version}"'
  '';

  dependencies = [
    cronsim
  ];

  nativeCheckInputs = [
    home-assistant
    pytest-cov-stub
    pytest-freezer
    pytest-homeassistant
    pytestCheckHook
  ];

  disabledTests = [
    # The sub-integration symlink hack is patched out by us
    "test_remove_entry_unlinks_sub_integrations"
    "test_setup_entry_loads_freshly_linked_sub_integration"
    "test_setup_entry_restarts_for_helpers_left_without_their_link"

    # snapshot is outdated
    "test_automation_case[conversation-trigger-slots-and-response-template]"

    # tests need to be updated for 2026.12.0 but
    # https://github.com/frenck/spook/pull/2471 doesn't apply cleanly
    "test_a_floor_that_got_an_area_since_is_left_alone"
    "test_a_label_put_to_use_since_is_left_alone"
    "test_a_registered_device_is_updated"
    "test_an_area_that_filled_up_since_is_left_alone"
    "test_an_automation_cannot_write_markup_into_the_notes_either"
    "test_device_is_spooks_and_runs_its_version"
    "test_explain_ghost_offers_what_the_menu_offers"
    "test_fix_flow_ignore_option_dismisses_issue"
    "test_fix_flow_manage_option_keeps_area"
    "test_fix_flow_remove_keeps_minimum_members"
    "test_fix_flow_remove_skips_now_known_tracker"
    "test_fix_flow_remove_survives_already_removed_area"
    "test_fix_flow_remove_yaml_group_aborts"
    "test_fix_flow_remove_yaml_person_aborts"
    "test_fix_ghost_leaves_a_form_to_a_person"
    "test_fix_ghost_refuses_what_the_flow_does_not_offer"
    "test_ignoring_an_issue_that_just_went_still_counts"
    "test_the_condition_ignores_an_issue_waiting_to_be_confirmed"
    "test_the_notes_survive_a_domain_that_is_not_loaded"
    "test_two_missing_settings_of_the_same_name_are_told_apart"
    "test_what_gets_written_is_what_the_dialog_described"
  ];

  disabledTestPaths = [
    # tests need to be updated for 2026.12.0 but
    # https://github.com/frenck/spook/pull/2471 doesn't apply cleanly
    "tests/ectoplasms/blueprint/test_update.py"
    "tests/ectoplasms/energy/repairs/test_unknown_references_flow.py"
    "tests/ectoplasms/lovelace/repairs/test_duplicate_resources_flow.py"
    "tests/ectoplasms/recorder/repairs/test_orphaned_statistics_flow.py"
  ];

  meta = {
    changelog = "https://github.com/frenck/spook/releases/tag/${finalAttrs.src.tag}";
    description = "Toolbox for Home Assistant";
    homepage = "https://spook.boo/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kkoniuszy ];
  };
})
