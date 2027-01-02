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
  version = "0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "tar";
    rev = "60696a7d9f92189e3bd60bad3a01f031499c30b7";
    hash = "sha256-u5Z5wN7yGl7JT5b5Gg7Q15U+YgovsI2vYEBVG6PINuU=";
  };

  cargoHash = "sha256-lvTpxaijkHuy5yeqRTjCQhZqWRozNBc0776zChJJBmY=";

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
