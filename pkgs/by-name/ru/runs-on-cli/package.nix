{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "runs-on-cli";
  version = "3.8.1";

  src = fetchFromGitHub {
    owner = "runs-on";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-O4BkHt86byXrY2B/v/7ZcdiS/WwSjd+Lax5qt3ChcYo=";
  };

  __structuredAttrs = true;

  postPatch = ''
    # Upstream bumps Go at a faster cadence than nixpkgs
    sed -i -E 's/^(go [0-9]+\.[0-9]+)\.[0-9]+$/\1/' go.mod
  '';

  vendorHash = "sha256-+tyU2gxHD62OwwmXxCTxswUYzGuFGzCc/Pb+P+SvxaM=";

  # Test spins up an httptest server, which needs a loopback bind
  __darwinAllowLocalNetworking = true;

  ldflags = [
    "-X roc/internal/version.Version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for RunsOn";
    homepage = "https://github.com/runs-on/cli";
    changelog = "https://github.com/runs-on/cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ shunueda ];
    mainProgram = "roc";
  };
})
