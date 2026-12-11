{
  buildPythonPackage,
  cbor2,
  fetchFromGitHub,
  git,
  hatch-vcs,
  hatchling,
  lib,
  nix-update-script,
  pyopenssl,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "smartthings-local";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.1.24";
=======
<<<<<<< HEAD
  version = "0.1.24";
=======
  version = "0.1.27";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.1.27";
=======
  version = "0.1.24";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "QuiteYellow";
    repo = "SmartThings-Local";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-YXQeNZDntIZQXs6yII1NNhDe7PCpvNlJzvLr/UA0SL0=";
=======
<<<<<<< HEAD
    hash = "sha256-YXQeNZDntIZQXs6yII1NNhDe7PCpvNlJzvLr/UA0SL0=";
=======
    hash = "sha256-QeuRcPWSyWuDlj6NYHYjsGw7CD9vn2BZUmJ01JvxKyY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-QeuRcPWSyWuDlj6NYHYjsGw7CD9vn2BZUmJ01JvxKyY=";
=======
    hash = "sha256-YXQeNZDntIZQXs6yII1NNhDe7PCpvNlJzvLr/UA0SL0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    cbor2
    pyopenssl
  ];

  nativeCheckInputs = [
    git
    pytestCheckHook
  ];

  disabledTests = [
    # import can't find pyopenssl for some reason
    "test_smartthings_local_imports_without_mqtt_demo_present"
    # timezone handling issues
    # assert 'GMT' in "clock sync (periodic) skipped: host clock reads 2000-01-01T00:00:00 Europe, outside the plausible window -- writing it could break the appliance's certificate verification"
    "test_a_skipped_write_names_the_zone_too"
    # AssertionError: assert '14:30:05 BST ->' in 'clock sync (periodic) /configuration/vs/0 = 2026-09-08T14:30:05 Europe -> 2.04'
    "test_the_log_line_names_the_zone_the_stamp_came_from"
  ];

  pythonImportsCheck = [
    "smartthings_local"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Local control of Samsung SmartThings appliances over cert-authenticated CoAP-DTLS. No cloud! Python library + Home Assistant MQTT bridge demo";
    homepage = "https://github.com/QuiteYellow/SmartThings-Local";
    changelog = "https://github.com/QuiteYellow/SmartThings-Local/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Scrumplex ];
  };
})
