{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  home-assistant,
  hassette-client,
  pytest-cov-stub,
  pytest-freezer,
  pytest-homeassistant,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "NodeJSmith";
  domain = "hassette";
  version = "0.10.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-hassette";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Rk2WpP2QIvA1bgJero0H8pafFzLuxq5Yd3Pgj/0PbAs=";
  };

  dependencies = [ hassette-client ];

  # The manifest pins the client release the integration was built against, but
  # the integration and client release independently, and the newer client
  # passes the full suite.
  ignoreVersionRequirement = [ "hassette-client" ];

  # Upstream's addopts pass coverage flags and a coverage gate; pytest-cov-stub
  # accepts them without measuring coverage. The repo-tooling tests want a git
  # checkout.
  nativeCheckInputs = [
    home-assistant
    pytest-cov-stub
    pytest-freezer
    pytest-homeassistant
    pytestCheckHook
  ];

  disabledTestPaths = [ "tests/tools" ];

  disabledTests = [
    # Upstream asserts the manifest pin equals the installed client, but nixpkgs
    # ignores that pin and ships a newer hassette-client.
    "test_tested_client_is_the_one_users_install"
  ];

  meta = {
    changelog = "https://github.com/NodeJSmith/hass-hassette/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Integration that exposes a hassette instance's apps and devices to Home Assistant";
    homepage = "https://github.com/NodeJSmith/hass-hassette";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
