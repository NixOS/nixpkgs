{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "helm-docs";
  version = "1.16.1";

  src = fetchFromGitHub {
    owner = "norwoodj";
    repo = "helm-docs";
    rev = "v${finalAttrs.version}";
    hash = "sha256-HDhR3I9z2SloFJqgDmclIpNjZFw+8Zh8lUqz6FVQ86s=";
  };

  vendorHash = "sha256-g+VfhvGlo/WqLdPdyVfTEKtRcR38eXn14eQ0CrAwD2U=";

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
