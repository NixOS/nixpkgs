{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  zlib,
  openssl,
  git,
  nix-update-script,
  libgit2,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-chain";
  version = "0.0.15";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dashed";
    repo = "git-chain";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wqS5Htwh1zeD9bqMc3+T7WBKAPRjNXJsgnZ95Ah0a/0=";
  };

  cargoHash = "sha256-QWXBf7MoibwIsBWzkDwXDMfLjZHlBlfn3BZPzfdi5u0=";

  env = {
    LIBZ_SYS_STATIC = 0;
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libgit2
    zlib
    openssl
  ];

  nativeCheckInputs = [ git ];

  checkFlags = [
    # these use the github cli (`gh`)
    "--skip=test_list_command_with_pr_flag"
    "--skip=test_gh_cli_not_installed"
    "--skip=test_pr_command_skips_existing_prs"
    "--skip=test_pr_command_with_draft_flag"
    "--skip=test_pr_command_creates_prs_for_chain"
    "--skip=test_status_command_with_pr_flag"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool for rebasing a chain of local git branches";
    homepage = "https://github.com/dashed/git-chain";
    license = lib.licenses.mit;
    mainProgram = "git-chain";
    maintainers = with lib.maintainers; [ bcyran ];
  };
})
