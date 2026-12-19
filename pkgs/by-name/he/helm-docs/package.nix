{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "helm-docs";
  version = "1.15.1";

  src = fetchFromGitHub {
    owner = "norwoodj";
    repo = "helm-docs";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ZBumGadRmEeiNazb1xQrRPbCUMepEiIrgYdCK2f6CrQ=";
  };

  vendorHash = "sha256-SF9rgpMgFbmdvTReQ84VzrDYl4w0g2Qaz+y3mVv9Qu4=";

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
