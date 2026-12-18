{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  aws-lc,
  bash,
  cacert,
  coreutils,
  gitMinimal,
  gnused,
  nodejs,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "arbitre";
  version = "3.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "arbitre";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TpCi0Od2W4hgYvJKS5Bbh4nOI8b4VYq8vy1EiKxNJUg=";
  };

  cargoHash = "sha256-8mOakZUp2DjlsTi8DaR+UqZZ3EousQkz2fCl4WtQ3Sg=";

  patches = [
    # https://github.com/jdx/arbitre/issues/447
    ./darwin-sandbox-available.patch
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  postPatch = ''
    substituteInPlace crates/arbitre-runner/tests/containers/main.rs \
      --replace-fail '#!/bin/bash' '#!${lib.getExe bash}' \
      --replace-fail 'PATH=/usr/local/bin:/usr/bin:/bin' 'PATH=/usr/local/bin:/usr/bin:/bin:${
        lib.makeBinPath [
          coreutils
          gnused
        ]
      }'

    # Assumes passwordless `sudo -n` on the host (FAKE_DOCKER does not bind-mount the sudo shim)
    substituteInPlace crates/arbitre-runner/tests/containers/tests.rs \
      --replace-fail '("container_mode_linux_cells", container_mode_linux_cells),' ""

    # Nested Landlock/seatbelt sandbox tests cannot run inside the Nix sandbox
    rm -rf crates/arbitre-runner/tests/sandbox_escape
    substituteInPlace crates/arbitre-runner/Cargo.toml \
      --replace-fail $'[[test]]\nname = "sandbox_escape"\nharness = false' ""
  '';

  cargoBuildFlags = [ "--package=arbitre" ];

  cargoTestFlags = [
    "--workspace"
    "--exclude=arbitre-wasm"
    "--exclude=xtask"
  ];

  preCheck = ''
    export NO_COLOR=1
  '';

  checkFlags = [
    # https://github.com/jdx/arbitre/issues/438
    "--skip=linter::baseline::mode_tests::the_temporary_file_is_private_and_the_mode_is_kept"
    "--skip=failing_shellcheck_is_an_error"
    # Needs network access to fetch jdx/workflows
    "--skip=own_workflows_plan_and_dry_run"
    # Assumes /usr/bin/env and FHS PATH (/bin, /usr/bin) for cat/sleep
    "--skip=sandbox::plain::tests::copy_errors_are_reported"
    "--skip=sandbox::plain::tests::empty_env_inherits_nothing"
    "--skip=sandbox::plain::tests::failed_watcher_start_still_cancels"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # macOS sandbox returns EPERM on lstat of sibling test paths
    "--skip=shims::tests::resolve_inside_refuses_links_out"
    "--skip=shims::tests::upload_files_skips_links_hidden_and_excluded"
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
