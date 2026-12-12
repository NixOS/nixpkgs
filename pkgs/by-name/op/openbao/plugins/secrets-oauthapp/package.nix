{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "openbao-plugin-secrets-oauthapp";
  version = "3.4.2";

  src = fetchFromGitHub {
    owner = "openbao";
    repo = "openbao-plugin-secrets-oauthapp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qzlxsEtbUQNOqA7yBsPunTACtPVb0yu2mr9hlT6jxc4=";
  };

  vendorHash = "sha256-O/0kHlcMtBxk+QgVEW/WUGgfp0Vz3haOnoxSGH9fD0A=";

  subPackages = [ "cmd/openbao-plugin-secrets-oauthapp" ];

  ldflags = [
    "-s"
  ];

  passthru = {
    pluginType = "secret";
    pluginName = "oauthapp";
    tests = { inherit (nixosTests) openbao; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "OpenBao secrets plugin for OAuth 2.0 supporting a variety of grant types";
    homepage = "https://github.com/openbao/openbao-plugin-secrets-oauthapp";
    changelog = "https://github.com/openbao/openbao-plugin-secrets-oauthapp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "openbao-plugin-secrets-oauthapp";
    maintainers = with lib.maintainers; [ kranzes ];
  };
})
