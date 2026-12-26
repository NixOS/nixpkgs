{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "cloudfoundry-cli-plugin-multiapps";
  version = "3.12.0";

  src = fetchFromGitHub {
    owner = "cloudfoundry";
    repo = "multiapps-cli-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tV7lhlbSVzf6ormfRuAxhNUIBI22ApQmDX5XhgQk0ts=";
  };

  vendorHash = "sha256-ZjeBHq7KYD26ewNC6I6Pf3dpDK6La5bdh4Z5xkLiL1U=";

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  # tests start local HTTP servers
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Cloud Foundry CLI plugin for deploying and managing multi-target applications (MTA)";
    homepage = "https://github.com/cloudfoundry/multiapps-cli-plugin";
    changelog = "https://github.com/cloudfoundry/multiapps-cli-plugin/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ vo1dsh4d0w ];
    mainProgram = "multiapps-cli-plugin";
  };
})
