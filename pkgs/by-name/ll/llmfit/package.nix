{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "llmfit";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.21";
=======
<<<<<<< HEAD
  version = "1.1.21";
=======
  version = "1.1.26";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.26";
=======
  version = "1.1.21";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AlexsJones";
    repo = "llmfit";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-q48hPucmCNSAn+3GpfRTWcVNzpWmS8FTBqUp1MXi2r8=";
  };

  cargoHash = "sha256-7tbX40FCv3aUvi3qHrU7nfOC7bRgK9DS1onaMu6eyGQ=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-KCoqr3N912EFLCQ5b4U79M30Qx1InW3cdG4u2cXBmT4=";
  };

  cargoHash = "sha256-a3K78oCiPApVwLpybqN9nq5s2o7ywMAGWP6XtGChk5M=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-q48hPucmCNSAn+3GpfRTWcVNzpWmS8FTBqUp1MXi2r8=";
  };

  cargoHash = "sha256-7tbX40FCv3aUvi3qHrU7nfOC7bRgK9DS1onaMu6eyGQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
