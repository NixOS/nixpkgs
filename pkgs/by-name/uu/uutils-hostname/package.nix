{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-hostname";
  version = "0-unstable-2026-12-20";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "hostname";
    rev = "005a651641840b61ee21d7a0356a4bc5971ac57a";
    hash = "sha256-28bzLDCfT3GseMhkEmqoNMqmnv9tUQ7Hpc4WSeu85zw=";
  };

  cargoHash = "sha256-afwkI1dMA1tShh8L/h+plx9JJxQn4O7WNJHFJQXX3k0=";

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
