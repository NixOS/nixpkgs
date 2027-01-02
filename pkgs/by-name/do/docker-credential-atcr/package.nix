{
  lib,
  stdenv,
  buildGoModule,
  fetchFromTangled,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "docker-credential-atcr";
  version = "0.1.4";
  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:e3kzdezk5gsirzh7eoqplc64";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rNgJLVORS3OtvK7LwFMApDK+UDGgNmbCX+xg607/aY0=";
  };

  vendorHash = "sha256-sTAq3SBtCo/AFarpPist8S2xsqyuMRkQyfx18P3B/Hs=";

  subPackages = [ "cmd/credential-helper" ];

  env = {
    CGO_ENABLED = 0;
    GOWORK = "off";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    mv $out/bin/credential-helper $out/bin/docker-credential-atcr
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd docker-credential-atcr \
      --bash <($out/bin/docker-credential-atcr completion bash) \
      --fish <($out/bin/docker-credential-atcr completion fish) \
      --zsh <($out/bin/docker-credential-atcr completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Docker credential helper for ATCR, the ATProto Container Registry";
    homepage = "https://atcr.io";
    downloadPage = "https://tangled.org/evan.jarrett.net/at-container-registry";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    mainProgram = "docker-credential-atcr";
  };
})
