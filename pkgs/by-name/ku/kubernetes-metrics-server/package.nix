{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "kubernetes-metrics-server";
  version = "0.9.2";

  src = fetchFromGitHub {
    owner = "kubernetes-sigs";
    repo = "metrics-server";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-Vt2xCffh05PsBxM/JIXO9U/MSiEvUgdfmzWJfvewbTU=";
  };

  vendorHash = "sha256-PK0+7XKrUVmIaFfPnZvJWWzy/XMvJbKcA8yKpqDyQBM=";

  preCheck = ''
    # the e2e test breaks the sandbox, so let's skip that
    rm test/e2e_test.go
  '';

  meta = {
    homepage = "https://github.com/kubernetes-sigs/metrics-server";
    description = "Kubernetes container resource metrics collector";
    mainProgram = "metrics-server";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ eskytthe ];
  };
})
