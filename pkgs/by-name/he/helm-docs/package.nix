{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "helm-docs";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "norwoodj";
    repo = "helm-docs";
    rev = "v${finalAttrs.version}";
    hash = "sha256-9xxUAkyY08WbeB6rzElpxlOOZayFwQzgr+ePs0YW80A=";
  };

  vendorHash = "sha256-jXRTovu2abQ/XLWVvdPWBhpyg1ipMNivM4THZEDGNhY=";

  subPackages = [ "cmd/helm-docs" ];
  ldflags = [
    "-w"
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  meta = {
    homepage = "https://github.com/norwoodj/helm-docs";
    description = "Tool for automatically generating markdown documentation for Helm charts";
    mainProgram = "helm-docs";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ sagikazarmark ];
  };
})
