{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  protobuf,
  zstd,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "iets";
  version = "0.5.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "numtide";
    repo = "iets";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h79WbLKIh53AZrM+dLIU8SzFK0YYgxNhSDFepmgl+8A=";
  };

  cargoHash = "sha256-skhEDbodZKzBxtchrNSTP8gKdcm/6dBnJYEGwukOI9Q=";

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    zstd
  ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  nativeCheckInputs = [
    gitMinimal
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast Nix evaluator and remote-build client in Rust";
    homepage = "https://github.com/numtide/iets";
    changelog = "https://github.com/numtide/iets/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [
      GaetanLepage
      mic92
      zimbatm
    ];
    mainProgram = "iets";
  };
})
