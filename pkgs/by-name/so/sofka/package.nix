{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  aws-lc,
  zstd,
  bashInteractive,
  cacert,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sofka";
  version = "0.44.1";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "nklmilojevic";
    repo = "sofka";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MOFtnjO1vTrWmuX8sOh8LE3NaQUPntD5ctmlGMcHwpQ=";
  };

  cargoHash = "sha256-+Jho0WTYFnJs1JNT32dhs3J1xceAYBhbFnVVORMWpFw=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  nativeCheckInputs = [
    bashInteractive
    cacert
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd sofka \
      --bash <($out/bin/sofka completion bash) \
      --fish <($out/bin/sofka completion fish) \
      --zsh <($out/bin/sofka completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Kubernetes TUI, reimagined in Rust";
    homepage = "https://sofka.rs/";
    downloadPage = "https://github.com/nklmilojevic/sofka";
    changelog = "https://github.com/nklmilojevic/sofka/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = with lib.maintainers; [
      kevinastone
      jakuzure
    ];
    mainProgram = "sofka";
    platforms = lib.platforms.unix;
  };
})
