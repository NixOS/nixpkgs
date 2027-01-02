{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zword";
  version = "0.2.7";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sai2fast";
    repo = "zword";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MJP6w0oiGqrdrUVV7hSsTHsCG0CEmIJdHESqAG5faIU=";
  };

  cargoHash = "sha256-k+db2Hfhop+Lo/6zfBo2kHyFaYZ2XPkx38lO1fUCZlY=";

  cargoBuildFlags = [
    "--bin"
    "zword"
    "--bin"
    "zword-mcp"
  ];

  # Full test suite compiles a 5896-test lib harness + 114 integration
  # test binaries, and path-trust tests fail in the Nix Linux sandbox
  # where `/` is owned by overflowuid (65534).
  cargoTestFlags = [
    "--test"
    "cli"
    "--test"
    "cli_entry"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "The reverse engineering engine built for AI agents. Decompile whole binaries in seconds; every answer is backed by the original bytes";
    homepage = "https://github.com/sai2fast/zword";
    changelog = "https://github.com/sai2fast/zword/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "zword";
  };
})
