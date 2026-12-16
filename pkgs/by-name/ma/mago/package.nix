{
  stdenv,
  lib,
  rustPackages_1_100,
  fetchFromGitHub,
  gitMinimal,
  installShellFiles,
  pkg-config,
  openssl,
  zstd,
  versionCheckHook,
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mago";
  version = "1.66.2";
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "carthage-software";
    repo = "mago";
    tag = finalAttrs.version;
    hash = "sha256-PejtgVG3xRRibHf0qBYT1srIwidOgiXmXHKIIrwL7Y0=";
    forceFetchGit = true; # Does not download all files otherwise
  };

  cargoHash = "sha256-VkYUU+iHas7b1qPVWswh/TAOrxOyXxvkMuSh6jd9bKo=";

  env = {
    # Get openssl-sys to use pkg-config
    OPENSSL_NO_VENDOR = 1;
  };

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    openssl
    zstd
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
