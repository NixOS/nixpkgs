{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  oniguruma,
  stdenv,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "treemd";
  version = "0.12.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Epistates";
    repo = "treemd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hieizkXLw+IiOFDhS6p+NMATWdEH6nVgTaPDqn1pmYA=";
  };

  cargoHash = "sha256-R62g2wIXjgcaI03V1WELVX6Qx+47dIo/7/d3JnKyn20=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ oniguruma ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # FSEvents cannot start a stream inside the Darwin build sandbox
    "--skip=tui::watcher::tests::only_events_for_the_watched_file_count"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "TUI/CLI markdown navigator with tree-based structural navigation";
    homepage = "https://github.com/Epistates/treemd";
    changelog = "https://github.com/Epistates/treemd/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ yiyu ];
    mainProgram = "treemd";
  };
})
