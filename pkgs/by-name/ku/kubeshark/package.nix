{
  stdenv,
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "kubeshark";
  version = "53.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "kubeshark";
    repo = "kubeshark";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hMqv2fxyFayqGwNyPZpQN4axRqDfY/OZQrG3LFvEB8g=";
  };

  vendorHash = "sha256-Q0LFX8ofKcXj9R+DiZXi7YXZJlo8RWAwokz72xW4lCw=";

  ldflags =
    let
      t = "github.com/kubeshark/kubeshark";
    in
    [
      "-s"
      "-X ${t}/misc.GitCommitHash=${finalAttrs.src.tag}"
      "-X ${t}/misc.Branch=master"
      "-X ${t}/misc.BuildTimestamp=0"
      "-X ${t}/misc.Platform=unknown"
      "-X ${t}/misc.Ver=${finalAttrs.version}"
    ];

  nativeBuildInputs = [ installShellFiles ];

  # Tests bind loopback sockets via httptest.
  __darwinAllowLocalNetworking = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd kubeshark \
      --bash <($out/bin/kubeshark completion bash) \
      --fish <($out/bin/kubeshark completion fish) \
      --zsh <($out/bin/kubeshark completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/kubeshark/kubeshark/releases/tag/v${finalAttrs.version}";
    description = "API Traffic Viewer for Kubernetes";
    mainProgram = "kubeshark";
    homepage = "https://kubeshark.com/";
    license = lib.licenses.asl20;
    longDescription = ''
      The API traffic viewer for Kubernetes providing real-time, protocol-aware visibility into Kubernetes’ internal network,
      Think TCPDump and Wireshark re-invented for Kubernetes
      capturing, dissecting and monitoring all traffic and payloads going in, out and across containers, pods, nodes and clusters.
    '';
    maintainers = with lib.maintainers; [
      qjoly
      miniharinn
    ];
  };
})
