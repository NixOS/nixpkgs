{
  lib,
  stdenv,
  bash,
  replaceVars,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  pkg-config,
  rust-jemalloc-sys,
  zstd,
  installShellFiles,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pyrefly";
  version = "1.5.3";

  src = fetchFromGitHub {
    owner = "pyrefly-org";
    repo = "pyrefly";
    tag = finalAttrs.version;
    hash = "sha256-yxksNDdZKot/XlCpV6MQ5eOT2EXO+BzrX8QskSgw3+4=";
  };

  buildAndTestSubdir = "pyrefly";

  cargoHash = "sha256-YWDvDmceGRMQdjOGOtFoc/PAsRCWxXzVmdxn7/bVfAY=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = [
    rust-jemalloc-sys
    zstd
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  patches = [
    (replaceVars ./fix-shebang.patch { bash = lib.getExe bash; })
  ];

  # redirect tests writing to /tmp
  preCheck = ''
    export TMPDIR=$(mktemp -d)
  '';

  # This test can deadlock
  checkFlags = [
    "--skip=test::lsp::lsp_interaction::file_watcher::test_incremental_pattern_addition"
  ];

  checkType = "debug";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd pyrefly \
      --bash <($out/bin/pyrefly completion --shell bash) \
      --fish <($out/bin/pyrefly completion --shell fish) \
      --zsh <($out/bin/pyrefly completion --shell zsh) \
      --powershell <($out/bin/pyrefly completion --shell powershell)
  '';

  # avoid autoupdates for *-dev.* tags
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=^([\\d.]+)$" ];
  };

  meta = {
    description = "Fast type checker and IDE for Python";
    homepage = "https://github.com/pyrefly-org/pyrefly";
    license = lib.licenses.mit;
    mainProgram = "pyrefly";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      cybardev
      QuiNzX
      evanwporter
    ];
  };
})
