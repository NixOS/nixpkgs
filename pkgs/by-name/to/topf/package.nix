{
  buildGo127Module,
  fetchFromGitHub,
  lib,
  versionCheckHook,
}:

buildGo127Module (finalAttrs: {
  pname = "topf";
  version = "0.7.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "postfinance";
    repo = "topf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m5g0W6ESPaw8ehFeO4Bm3RRB+cVlpa3IExI93U5JpqQ=";
  };

  vendorHash = "sha256-JK1QvB1gZuQ4wfgEnt94i9DiKgr5j47CDzCdS2/95vY=";

  subPackages = [ "cmd/topf" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  meta = {
    description = "CLI for managing Talos based Kubernetes clusters";
    longDescription = ''
      TOPF (Talos Orchestrator by PostFinance) manages Talos based
      Kubernetes clusters. It provides functionality for bootstrapping
      new clusters, resetting existing ones, and applying configuration
      changes.
    '';
    homepage = "https://github.com/postfinance/topf";
    changelog = "https://github.com/postfinance/topf/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "topf";
    maintainers = with lib.maintainers; [ mdnix ];
  };
})
