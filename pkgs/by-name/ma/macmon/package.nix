{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "macmon";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "vladkens";
    repo = "macmon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-c5p26gcK+AaZcnseU02h9Kynz4xPlvNt+fyPH1bMEDg=";
  };

  cargoHash = "sha256-OL47LMVw1tSY5nbUF600pgiDNk+zqy9RUlfgVxX+pbY=";

  checkFlags = [
    # Read launchd through /bin/ps, which is unavailable in the sandbox
    "--skip=procs::tests::ps_rows_are_reused_until_the_next_run"
    "--skip=procs::tests::samples_current_process"
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sudoless performance monitoring for Apple Silicon processors";
    homepage = "https://github.com/vladkens/macmon";
    changelog = "https://github.com/vladkens/macmon/releases/tag/${finalAttrs.src.tag}";
    platforms = [ "aarch64-darwin" ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      baptiste0928
      schrobingus
    ];
    mainProgram = "macmon";
  };
})
