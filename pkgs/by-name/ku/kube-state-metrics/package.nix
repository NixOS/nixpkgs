{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "kube-state-metrics";
  version = "2.21.0";

  src = fetchFromGitHub {
    owner = "kubernetes";
    repo = "kube-state-metrics";
    rev = "v${finalAttrs.version}";
    hash = "sha256-FvgxcRN9MHc4TX3blEZ2+tyrIc1U0kiIfxt5Qt3QsNw=";
  };

  vendorHash = "sha256-RR7r9wwoJTBjGaICpvKatWGSXyAQK/P7PfBiZRlWyyQ=";

  excludedPackages = [
    "./tests/e2e"
    "./tools"
  ];

  meta = {
    homepage = "https://github.com/kubernetes/kube-state-metrics";
    description = "Add-on agent to generate and expose k8s cluster-level metrics";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.eskytthe ];
    platforms = lib.platforms.unix;
  };
})
