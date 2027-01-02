{
  stdenv,
  lib,
  rustPackages_1_100,
  fetchFromGitHub,
  aws-lc,
  gitMinimal,
  installShellFiles,
  pkg-config,
  rust-jemalloc-sys,
  zstd,
  versionCheckHook,
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mago";
  version = "1.74.1";
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "carthage-software";
    repo = "mago";
    tag = finalAttrs.version;
    hash = "sha256-vX4dsIqq9FlH76J84ouMiD9Hx2QTsYiSvuDdLSso/lw=";
    forceFetchGit = true; # Does not download all files otherwise
  };

  cargoHash = "sha256-YL/QrXevsz02/0v2B8Mwdz7IeeVM3KZ8NicXeCQ5gZQ=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    rust-jemalloc-sys
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd mago \
      --bash <("$out/bin/mago" generate-completions bash) \
      --zsh <("$out/bin/mago" generate-completions zsh) \
      --fish <("$out/bin/mago" generate-completions fish)
  '';

  nativeCheckInputs = [ gitMinimal ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    changelog = "https://github.com/carthage-software/mago/releases/tag/${finalAttrs.version}";
    description = "Toolchain for PHP that aims to provide a set of tools to help developers write better code";
    homepage = "https://github.com/carthage-software/mago";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      atomicptr
      hythera
      patka
    ];
    mainProgram = "mago";
  };
})
