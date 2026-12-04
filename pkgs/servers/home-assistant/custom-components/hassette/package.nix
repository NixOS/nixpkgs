{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  home-assistant,
  hassette-client,
  pytest-cov,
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
  # the server and this integration release independently.
  ignoreVersionRequirement = [ "hassette-client" ];

  # Upstream's addopts carry a `--cov-fail-under=95` gate, so pytest-cov is
  # needed as a check input. The repo-tooling tests want a git checkout.
  nativeCheckInputs = [
    home-assistant
    pytest-cov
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
    changelog = "https://github.com/NodeJSmith/hass-hassette/releases/tag/${finalAttrs.src.tag}";
    description = "Integration that exposes a hassette instance's apps and devices to Home Assistant";
    homepage = "https://github.com/NodeJSmith/hass-hassette";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
