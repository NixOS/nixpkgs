{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "llmfit";
  version = "1.1.26";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AlexsJones";
    repo = "llmfit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KCoqr3N912EFLCQ5b4U79M30Qx1InW3cdG4u2cXBmT4=";
  };

  cargoHash = "sha256-a3K78oCiPApVwLpybqN9nq5s2o7ywMAGWP6XtGChk5M=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  # These seem to rely on system state that we do not have inside nix builds
  checkFlags = [
    "--skip=json_apple_gpu_skips_successful_text_probe"
    "--skip=json_apple_gpu_survives_failed_text_probe"
    "--skip=text_probe_recovers_when_json_fails"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "TUI to find LLM models right sized for the system's RAM, CPU, and GPU";
    homepage = "https://github.com/AlexsJones/llmfit";
    changelog = "https://github.com/AlexsJones/llmfit/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      matthiasbeyer
    ];
    mainProgram = "llmfit";
  };
})
