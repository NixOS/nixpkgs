{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mihomo-king";
  version = "2.7.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jokergaming";
    repo = "mihomo-king";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+xugTvI9LU1qwgVjHU+XEKj2ZZoCDn13XngRWCIVIw4=";
  };

  vendorHash = "sha256-cERBUF4PIgw6M9xuoB4dB2EYNGYyD6qWORlASioHFfk=";
  subPackages = [ "." ];
  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X mihomo-king/internal/cli.Version=v${finalAttrs.version}"
  ];

  # Tests execute generated scripts with a hard-coded /bin/sh.
  doCheck = false;

  nativeBuildInputs = [ installShellFiles ];
  postInstall = ''
    installShellCompletion --cmd mihomo-king \
      --bash <("$out/bin/mihomo-king" completion bash) \
      --zsh <("$out/bin/mihomo-king" completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Terminal UI and CLI for managing Mihomo, sing-box, and Xray";
    homepage = "https://github.com/jokergaming/mihomo-king";
    changelog = "https://github.com/jokergaming/mihomo-king/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jokergaming ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "mihomo-king";
  };
})
