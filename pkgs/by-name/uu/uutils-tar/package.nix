{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-tar";
  version = "0-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "tar";
    rev = "456598b3e6276f9756214fc5a9ae77528a3c0aa3";
    hash = "sha256-ceHVumiP4PbSXCCQQAtzY+VlTlczhCeyK4Vdt1aCJCI=";
  };

  cargoHash = "sha256-y70QUPexK8vnObbVBZZoaWeQkzASXeKrGKg4y9//KCw=";

  cargoBuildFlags = [ "--workspace" ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      "--version-regex=^(?!latest-commit.*)(.*)$"
    ];
  };

  meta = {
    description = "Rust implementation of tar";
    homepage = "https://github.com/uutils/tar";
    license = lib.licenses.mit;
    mainProgram = "tarapp";
    maintainers = with lib.maintainers; [ kyehn ];
    platforms = lib.platforms.unix;
  };
})
