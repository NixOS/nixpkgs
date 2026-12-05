{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ifchange";
  version = "0.3.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "slnc";
    repo = "ifchange";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sexhTBNbI7qQ75IyB9q+w8clPVCONHeDUOkSazuqk00=";
  };

  cargoHash = "sha256-Y+9uu9auLEjxe/EcJ37j9mE1lte11hpM5z2i2aq/Zas=";

  checkFlags = [
    # Assumes tests run from a Git checkout; fetchFromGitHub strips .git.
    "--skip=engine::resolve::tests::find_repo_root_accepts_relative_start"
    # Requires the test fixtures, which are not included in the release tarball.
    "--skip=introducing_ifchange_does_not_require_target_change"
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Enforce atomic cross-file changes via LINT.IfChange / LINT.ThenChange directives";
    homepage = "https://github.com/slnc/ifchange";
    changelog = "https://github.com/slnc/ifchange/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "ifchange";
  };
})
