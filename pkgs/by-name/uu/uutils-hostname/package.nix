{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-hostname";
  version = "0-unstable-2026-12-02";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "hostname";
    rev = "8ceec16ea2c93227ecda35e1651f6175a8e422f7";
    hash = "sha256-/+QNqws300atR6QtUlS8UdN7Y9bmUdSVgZkldWnMrWc=";
  };

  cargoHash = "sha256-M9Un5gf6WXH5vS7Y+yWkSz5wPrN+Z4o4KdOFLmMVehw=";

  cargoBuildFlags = [ "--package=uu_hostname" ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Rust reimplementation of the hostname project";
    homepage = "https://github.com/uutils/hostname";
    license = lib.licenses.mit;
    mainProgram = "hostname";
    maintainers = with lib.maintainers; [ kyehn ];
    platforms = lib.platforms.unix;
  };
})
