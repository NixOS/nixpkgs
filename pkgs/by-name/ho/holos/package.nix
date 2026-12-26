{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  holos,
  kubectl,
  kustomize,
  kubernetes-helm,
}:
buildGoModule (finalAttrs: {
  pname = "holos";
  version = "0.108.2";

  src = fetchFromGitHub {
    owner = "holos-run";
    repo = "holos";
    rev = "v${finalAttrs.version}";
    hash = "sha256-hHzU1h+XnRsTewwn1HDgNrqSlTnW/ZUMrQ+4LJ37bx4=";
  };

  vendorHash = "sha256-wNyxksN0B8RTWCBfSytmProWbPA9aRmXL1xn6ZIwf5s=";

  ldflags = [
    "-w"
    "-X github.com/holos-run/holos/version.GitDescribe=v${finalAttrs.version}"
    "-X github.com/holos-run/holos/version.GitCommit=${finalAttrs.src.rev}"
    "-X github.com/holos-run/holos/version.GitTreeState=clean"
    # fix time for deterministic builds
    "-X github.com/holos-run/holos/version.BuildDate=1970-01-01T00:00:00Z"
  ];

  subPackages = [ "cmd/holos" ];

  nativeCheckInputs = [
    kubernetes-helm
    kubectl
    kustomize
  ];

  passthru.tests.version = testers.testVersion {
    package = holos;
    command = "holos --version || true";
    version = "${finalAttrs.version}";
  };

  meta = {
    description = "Holos CLI tool";
    homepage = "https://github.com/holos-run/holos";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ cameronraysmith ];
    mainProgram = "holos";
  };
})
