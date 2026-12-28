{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "kueuectl";
  version = "0.21.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "kubernetes-sigs";
    repo = "kueue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KWN7wbCuqEApzJwwoOw645BE4XQmsbVfxXa6i686HGs=";
  };

  vendorHash = null;

  subPackages = [ "cmd/kueuectl" ];

  ldflags = [
    "-s"
    "-w"
    "-X=sigs.k8s.io/kueue/pkg/version.GitVersion=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    ln -s $out/bin/kueuectl $out/bin/kubectl-kueue
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd kueuectl \
      --bash <($out/bin/kueuectl completion bash) \
      --fish <($out/bin/kueuectl completion fish) \
      --zsh <($out/bin/kueuectl completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for Kueue, a Kubernetes-native job queueing system";
    homepage = "https://kueue.sigs.k8s.io/docs/reference/kubectl-kueue/";
    changelog = "https://github.com/kubernetes-sigs/kueue/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ highpon ];
    mainProgram = "kueuectl";
  };
})
