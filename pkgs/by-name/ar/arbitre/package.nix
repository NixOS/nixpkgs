{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  aws-lc,
  cacert,
  coreutils,
  gitMinimal,
  nodejs_24,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "arbitre";
  version = "3.2.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "arbitre";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ub8JLkw7vcxTZ/DPKiA+nrFB3g7PQeaGWOVy+tTbWcM=";
  };

  cargoHash = "sha256-WcpYuNxxDaFYPwqP5mx+trG6RzlDjy7FBavs74shQiY=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  postPatch = ''
    # Command::new("sleep").env_clear() clears PATH, so lookup fails outside FHS
    substituteInPlace crates/arbitre-runner/tests/sandbox_escape/linux.rs \
      --replace-fail 'Command::new("sleep")' 'Command::new("${lib.getExe' coreutils "sleep"}")'
  '';

  cargoBuildFlags = [ "--package=arbitre" ];

  cargoTestFlags = [
    "--workspace"
    "--exclude=arbitre-wasm"
    "--exclude=xtask"
  ];

  # containers tests assert plain-text output without ANSI color escapes
  preCheck = ''
    export NO_COLOR=1
  '';

  checkFlags = [
    # Needs network access to fetch jdx/workflows
    "--skip=own_workflows_plan_and_dry_run"
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    cacert
    gitMinimal
    # node_action_pre_post_state requires Node.js 24 (`using: node24`)
    nodejs_24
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
