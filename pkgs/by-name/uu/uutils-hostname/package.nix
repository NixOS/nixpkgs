{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-hostname";
  version = "0-unstable-2026-12-09";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "hostname";
    rev = "4521363fed3aefc6133ae6171044a4283b432a42";
    hash = "sha256-RPU+ieZJ7U4n/AyhkNLwREtpDBsGrIJsLD9gf3yxBM0=";
  };

  cargoHash = "sha256-rqkKE2bNIQrclGpnmERZAn9eFSIZndlrfusGLdVnWfY=";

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
