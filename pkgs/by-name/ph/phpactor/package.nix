{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
  php,
  versionCheckHook,
}:
php.buildComposerProject2 (finalAttrs: {
  pname = "phpactor";
  version = "2026.11.22.0";

  src = fetchFromGitHub {
    owner = "phpactor";
    repo = "phpactor";
    tag = finalAttrs.version;
    hash = "sha256-q07GlPSojnhgp7U1YwJO5NDYmK9gZhswXebdQ8UGXxY=";
  };

  vendorHash = "sha256-Zh6hBxFyv5Qs6yhadUYAq2bAmF8x8zDVzzj1McY+uqc=";

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd phpactor \
      --bash <(php $out/bin/phpactor completion bash) \
      --fish <(php $out/bin/phpactor completion fish) \
      --zsh <(php $out/bin/phpactor completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    changelog = "https://github.com/phpactor/phpactor/releases/tag/${finalAttrs.version}";
    description = "Mainly a PHP Language Server";
    homepage = "https://github.com/phpactor/phpactor";
    license = lib.licenses.mit;
    mainProgram = "phpactor";
    maintainers = [ lib.maintainers.patka ];
  };
})
