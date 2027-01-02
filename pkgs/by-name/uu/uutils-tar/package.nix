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
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "tar";
    rev = "d67513f0cf50e0b7c22347bfad51a24b50564801";
    hash = "sha256-aE9BZOqtepjGVD5NcdzpNpNcGYQHZsf2soHiq0aheYE=";
  };

  cargoHash = "sha256-mugZilR1zie7FvCjKUqkDSzb/h7Gab393kmk/EUfrHg=";

  cargoBuildFlags = [ "--workspace" ];

  # Nix sandbox forbids setting setuid bits.
  checkFlags = [
    "--skip"
    "test_create_keeps_permission_and_set_id_bits"
  ];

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
