{
  lib,
  stdenv,
  buildGoModule,
  installShellFiles,
  opentodo,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "opentodo-cli";
  inherit (opentodo) version src vendorHash;

  __structuredAttrs = true;

  subPackages = [ "cmd/ot" ];

  # Static, as upstream builds it.
  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ot \
      --bash <($out/bin/ot completion bash) \
      --fish <($out/bin/ot completion fish) \
      --zsh <($out/bin/ot completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Command-line client for OpenTodo";
    homepage = "https://open-todo.app";
    changelog = "https://github.com/OpenTodoApp/OpenTodo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ Shrub24 ];
    mainProgram = "ot";
  };
})
