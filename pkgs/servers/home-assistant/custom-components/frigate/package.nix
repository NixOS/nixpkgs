{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,

  # dependencies
  hass-web-proxy-lib,
  titlecase,

  # tests
  homeassistant,
  pytest-aiohttp,
  pytest-cov-stub,
  pytest-homeassistant-custom-component,
  pytest-timeout,
  pytestCheckHook,
}:

buildHomeAssistantComponent rec {
  owner = "blakeblackshear";
  domain = "frigate";
  version = "5.16.0";

  src = fetchFromGitHub {
    owner = "blakeblackshear";
    repo = "frigate-hass-integration";
    tag = "v${version}";
    hash = "sha256-+f56j55dqrhEx5vjaGx78cXhFo7GPZ/HAXsDCt29+H4=";
  };

  patches = [
    # https://github.com/blakeblackshear/frigate-hass-integration/pull/1096
    ./async-publish-compat.patch
  ];

  dependencies = [
    hass-web-proxy-lib
    titlecase
  ];

  nativeCheckInputs = [
    homeassistant
    pytest-aiohttp
    pytest-cov-stub
    pytest-homeassistant-custom-component
    pytest-timeout
    pytestCheckHook
  ]
  ++ (homeassistant.getPackages "mqtt" homeassistant.python3Packages)
  ++ (homeassistant.getPackages "stream" homeassistant.python3Packages);

  disabledTests = [
    # https://github.com/blakeblackshear/frigate-hass-integration/issues/922
    "test_binary_sensor_device_info"
    # https://github.com/blakeblackshear/frigate-hass-integration/issues/1121
    "test_camera_device_info"
    "test_get_frigate_via_device_legacy"
    "test_entry_remove_old_devices"
    "test_profile_select_option"
    "test_profile_select_device_info"
    "test_per_camerazone_device_info"
    "test_per_entry_device_info"
    "test_switch_device_info"
  ];

  disabledTestPaths = [
    # https://github.com/blakeblackshear/frigate-hass-integration/issues/907
    "tests/test_media_source.py"
  ];

  meta = {
    description = "Provides Home Assistant integration to interface with a separately running Frigate service";
    homepage = "https://github.com/blakeblackshear/frigate-hass-integration";
    changelog = "https://github.com/blakeblackshear/frigate-hass-integration/releases/tag/v${version}";
    maintainers = with lib.maintainers; [ presto8 ];
    license = lib.licenses.mit;
  };
}
