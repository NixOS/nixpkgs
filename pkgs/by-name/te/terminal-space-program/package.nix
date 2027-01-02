{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "terminal-space-program";
  version = "1.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jasonfen";
    repo = "terminal-space-program";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/LoI8slLngLVCPJoKMM6R/GFsgU/9FNB3CZ7IoZAAI0=";
  };

  vendorHash = "sha256-qqywFQG/qkgIdnTnMpA5efdlnJjzzKsW5C5cOzMiTdw=";

  ldflags = [
    "-X github.com/jasonfen/terminal-space-program/internal/version.Version=${finalAttrs.version}"
  ];

  env.CGO_ENABLED = 0;

  # Upstream gates its slow simulation tests behind -short (CI runs them all);
  # without it internal/sim alone hits Go's 10 min test timeout on Hydra.
  checkFlags = [ "-short" ];

  __darwinAllowLocalNetworking = true; # the server/multiplayer tests need local networking

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal-native orbital-mechanics rocket simulator";
    homepage = "https://terminalspaceprogram.com";
    changelog = "https://github.com/jasonfen/terminal-space-program/blob/main/docs/version-history.md";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      tomasrivera
      jasonfen
    ];
    mainProgram = "terminal-space-program";
  };
})
