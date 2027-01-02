{
  lib,
  rustPackages_1_100,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rscue";
  version = "0.18.0";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "cuenv";
    repo = "cuenv";
    tag = "rscue/${finalAttrs.version}";
    hash = "sha256-Sukt6l76DK3nUGjeo15qCzWXA9slyt1jc95K2Yx8boI=";
  };

  cargoHash = "sha256-Ey3SW096mK4O2qlogGYkyC+ko+0J/eRX84mzgZoxIoM=";

  cargoBuildFlags = [
    "-p"
    "rscue-cli"
  ];

  cargoTestFlags = [
    "--package=rscue-cli"
    "--package=rscue-core"
    "--package=rscue-evaluator"
    "--package=rscue-export"
    "--package=rscue-hir"
    "--package=rscue-loader"
    "--package=rscue-parser"
    "--package=rscue-stdlib"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  nativeCheckInputs = [
    gitMinimal
  ];

  # Isolates each test in its own process to avoid ETXTBSY races when parallel
  # tests write and execute temporary shell scripts.
  useNextest = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=rscue/(.*)" ];
  };

  meta = {
    description = "Fast, standalone Rust implementation of the CUE configuration language evaluator, validator, exporter, and CLI";
    homepage = "https://github.com/cuenv/cuenv/tree/main/crates/rscue";
    changelog = "https://github.com/cuenv/cuenv/releases/tag/rscue/${finalAttrs.version}";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      rawkode
    ];
    mainProgram = "rscue";
  };
})
