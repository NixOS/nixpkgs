{
  lib,
  stdenv,
  buildGo127Module,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  installShellFiles,
}:

buildGo127Module (finalAttrs: {
  pname = "kafkactl";
  version = "5.22.0";

  src = fetchFromGitHub {
    owner = "deviceinsight";
    repo = "kafkactl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M0BvrJFfQjbDlvjzDF+yZDBpX1OIHfxODL8JhUPYXKk=";
  };

  vendorHash = "sha256-6ZT6uMnI2F+zVDGCOH8WxH/B5herED0ZnGv3RSKvlyI=";

  ldflags =
    let
      module = "github.com/deviceinsight/kafkactl/v5"; # Output of running `go list -m`
      buildTime = "1970-01-01T00:00:00+00:00"; # Output of running `date --iso-8601=seconds --utc --date='@0'`
    in
    [
      "-X ${module}/cmd.Version=${finalAttrs.version}"
      "-X ${module}/cmd.GitCommit=${finalAttrs.src.tag}"
      "-X ${module}/cmd.BuildTime=${buildTime}"
    ];

  doCheck = false;

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd kafkactl \
      --bash <($out/bin/kafkactl completion bash) \
      --fish <($out/bin/kafkactl completion fish) \
      --zsh <($out/bin/kafkactl completion zsh)
  '';

  meta = {
    homepage = "https://github.com/deviceinsight/kafkactl";
    changelog = "https://github.com/deviceinsight/kafkactl/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Command Line Tool for managing Apache Kafka";
    mainProgram = "kafkactl";
    longDescription = ''
      A command-line interface for interaction with Apache Kafka.
      Features:
      - command auto-completion for bash, zsh, fish shell including dynamic completion for e.g. topics or consumer groups
      - support for avro schemas
      - Configuration of different contexts
      - directly access kafka clusters inside your kubernetes cluster
    '';
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kpbaks ];
  };
})
