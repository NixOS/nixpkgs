{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  fetchNpmDeps,
  aiofiles,
  home-assistant,
  joserfc,
  nodejs,
  npmHooks,
  pytestCheckHook,
  pytest-homeassistant,
  pytest-cov-stub,
}:

buildHomeAssistantComponent rec {
  owner = "christaangoossens";
  domain = "auth_oidc";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "christiaangoossens";
    repo = "hass-oidc-auth";
    tag = "v${version}";
    hash = "sha256-4Rr4v9vju8AEXqEB/J3O0hdcPqsHMhIOMUp0g6BHhE8=";
  };

  postPatch = ''
    # This test imports directly from auth_oidc, but the component is installed
    # under custom_components.auth_oidc
    substituteInPlace tests/test_hass_webserver.py \
      --replace-fail "from auth_oidc" "from custom_components.auth_oidc"
  '';

  env.npmDeps = fetchNpmDeps {
    name = "${domain}-npm-deps";
    inherit src;
    hash = "sha256-1vRDQo72Ecd5Il/slNr/IsejUqcW3Qd8AYCduEsRfzU=";
  };

  nativeBuildInputs = [
    npmHooks.npmConfigHook
    nodejs
  ];

  dependencies = [
    aiofiles
    joserfc
  ];

  postBuild = ''
    npm run css
  '';

  nativeCheckInputs = [
    home-assistant
    pytestCheckHook
    pytest-cov-stub
    pytest-homeassistant
  ];

  meta = {
    changelog = "https://github.com/christiaangoossens/hass-oidc-auth/releases/tag/v${version}";
    description = "OpenID Connect authentication provider for Home Assistant";
    homepage = "https://github.com/christiaangoossens/hass-oidc-auth";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
  };
}
