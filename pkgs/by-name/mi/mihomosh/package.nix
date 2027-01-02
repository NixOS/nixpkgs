{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  installShellFiles,
  pkg-config,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mihomosh";
  version = "2.3.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "SamuNatsu";
    repo = "mihomosh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wjZILa3wGM/pmIS9wGNSdxOvZrOh0rEhRNJcg4oVpTw=";
  };

  cargoHash = "sha256-HxF7dpvYwNmsWO1UQDQ9kHnMAbCa09Zh2qC4BujOiBQ=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd mihomosh \
      --bash <($out/bin/mihomosh shell-completion bash) \
      --fish <($out/bin/mihomosh shell-completion fish) \
      --zsh <($out/bin/mihomosh shell-completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI toolkit for Mihomo";
    homepage = "https://github.com/SamuNatsu/mihomosh";
    changelog = "https://github.com/SamuNatsu/mihomosh/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ NikoPit ];
    mainProgram = "mihomosh";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
