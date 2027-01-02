{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pyprojectVersionPatchHook,
  rustPlatform,
  zeroconf,
  pytest-asyncio,
  pytest-timeout,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "raydriver";
  version = "1.3.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "barebaric";
    repo = "raydriver";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PpKh8wVH0aX/gHhqNatBGVQd85nhXuttVK7OyzAWppI=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-VBRw3FzKcZhCLJ55N9cr7sH5Odwbo6mit/hsOJr78go=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    pyprojectVersionPatchHook
  ];

  dependencies = [ zeroconf ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-timeout
    pytestCheckHook
  ];

  # Serial port enumeration panics in the sandbox, which has no
  # /sys/class/tty; the daemon lists the ports in its replies, so its
  # round-trip tests fail the same way.
  disabledTests = [
    "test_add_device_creates_config"
    "test_add_device_preserves_config_and_upserts"
    "test_amain_daemon_add_remove"
    "test_amain_daemon_status_without_service"
    "test_amain_scan_runs_without_log_file"
    "test_connection"
    "test_device_list_includes_configured"
    "test_info_daemon"
    "test_info_serial_missing"
    "test_list_configured"
    "test_remove_device"
    "test_returns_a_list_of_dicts"
    "test_scan_json"
    "test_tls_roundtrip"
    "test_token_auth_roundtrip"
    "test_usb_fields_are_consistent"
    "test_welcome_and_device_list"
  ];

  pythonImportsCheck = [ "raydriver" ];

  meta = {
    description = "Rust-native machine drivers for Rayforge, with Python bindings";
    homepage = "https://github.com/barebaric/raydriver";
    changelog = "https://github.com/barebaric/raydriver/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "raydriver";
    maintainers = with lib.maintainers; [ kanagawamarcos ];
  };
})
