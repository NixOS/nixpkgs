{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "trzsz-ssh";
  version = "0.1.30";

  src = fetchFromGitHub {
    owner = "trzsz";
    repo = "trzsz-ssh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tipZEcypvdF7iLeb9ZVmz4mk0N1FlrFFwrncwq6QrVM=";
  };

  vendorHash = "sha256-mWtrVy6noTnN3dQax5Ix+TXHGrBcRoLAE1Vnbh75O9c=";

  ldflags = [
    "-s"
    "-w"
  ];

  # Allow tests to bind to localhost in the Darwin sandbox
  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-v";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Highly OpenSSH-compatible client with extended features";
    homepage = "https://trzsz.github.io/tssh";
    changelog = "https://github.com/trzsz/trzsz-ssh/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      wineee
      lonnywong
    ];
    mainProgram = "tssh";
  };
})
