{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  aws-lc,
  cacert,
  gitMinimal,
  nodejs,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "arbitre";
  version = "3.3.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "arbitre";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1GqxWjevc3SX1Dr7JAmS9GJEprCJk/mYVao+mcYlE2g=";
  };

  cargoHash = "sha256-WxCOQvV0anA8EO0cZtNrg3qqu1BMHtRa+z+ZKRJf0XI=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  cargoBuildFlags = [ "--package=arbitre" ];

  cargoTestFlags = [
    "--workspace"
    "--exclude=arbitre-wasm"
    "--exclude=xtask"
  ];

  checkFlags = [
    # Needs network access to fetch jdx/workflows
    "--skip=own_workflows_plan_and_dry_run"
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    cacert
    gitMinimal
    nodejs
    writableTmpDirAsHomeHook
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd arbitre \
      --bash <($out/bin/arbitre --completion=bash) \
      --fish <($out/bin/arbitre --completion=fish) \
      --nushell <($out/bin/arbitre --completion=nu) \
      --powershell <($out/bin/arbitre --completion=powershell) \
      --zsh <($out/bin/arbitre --completion=zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Static checker for GitHub Actions workflow files";
    homepage = "https://arbitre.jdx.dev";
    changelog = "https://github.com/jdx/arbitre/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      airrnot
      malix
    ];
    mainProgram = "arbitre";
  };
})
