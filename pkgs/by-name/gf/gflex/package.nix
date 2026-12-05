{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "gflex";
  version = "0.4.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jzbz";
    repo = "gflex";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+MR5IF9wT3XZKJ1Y6mTfOW7ogd6vi/1WcuCgeqxF95o=";
  };

  vendorHash = "sha256-P6866QziKScrTC48pxLKr2cS57t0dHzonDVOQDM7DNo=";

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/jzbz/gflex/internal/cli.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    install -Dm644 packaging/udev/70-gflex.rules $out/lib/udev/rules.d/70-gflex.rules
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd gflex \
      --bash <($out/bin/gflex completion bash) \
      --fish <($out/bin/gflex completion fish) \
      --zsh <($out/bin/gflex completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Program Werewolf VFLEX USB-C PD adapters over USB-MIDI";
    homepage = "https://github.com/jzbz/gflex";
    changelog = "https://github.com/jzbz/gflex/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jzbz ];
    mainProgram = "gflex";
    platforms = lib.platforms.linux;
  };
})
