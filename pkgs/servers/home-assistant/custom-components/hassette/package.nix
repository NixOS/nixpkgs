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
  version = "0.9.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-hassette";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CEXHtlR1YPv7XBBX5R65TPXLT4EbM7hHNrSJQ3VtWqI=";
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

  meta = {
    changelog = "https://github.com/NodeJSmith/hass-hassette/releases/tag/${finalAttrs.src.tag}";
    description = "Integration that exposes a hassette instance's apps and devices to Home Assistant";
    homepage = "https://github.com/NodeJSmith/hass-hassette";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
