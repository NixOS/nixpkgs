{
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  lib,
  sqlite,
  stdenv,
  unixtools,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "dexter";
  version = "0.8.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "remoteoss";
    repo = "dexter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gDW7CiHO/MHpKXVaXXWm8oecFYVQJjglaKYRhC4P7X4=";
  };

  vendorHash = "sha256-HETWmlMx0bUp33z398IgRKgdiDSmxxqY2LHyk06+IpA=";
  proxyVendor = true;

  tags = [ "libsqlite3" ];

  ldflags = [
    "-s"
  ];

  nativeCheckInputs = [ unixtools.ps ];

  nativeBuildInputs = [ installShellFiles ];
  buildInputs = [ sqlite ];

  postInstall = ''
    mv $out/bin/cmd $out/bin/dexter
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dexter \
      --bash <($out/bin/dexter completion bash) \
      --fish <($out/bin/dexter completion fish) \
      --zsh <($out/bin/dexter completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  meta = {
    description = "Fast, full-featured Elixir LSP optimized for large codebases";
    homepage = "https://github.com/remoteoss/dexter";
    changelog = "https://github.com/remoteoss/dexter/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ adamcstephens ];
    mainProgram = "dexter";
  };
})
