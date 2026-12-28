{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "snpguest";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "virtee";
    repo = "snpguest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BLd/oO0j0U60jIPjWAl5PbAE6g3PmevZldyAavPcSGY=";
  };

  cargoHash = "sha256-9X0ff6U8nUJIcR6nY5Wm5YYuOWSd5deY2z4YnmUq9J4=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  env.OPENSSL_NO_VENDOR = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool for interacting with SEV-SNP guest environment";
    homepage = "https://github.com/virtee/snpguest";
    changelog = "https://github.com/virtee/snpguest/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      katexochen
      charludo
    ];
    mainProgram = "snpguest";
    platforms = [ "x86_64-linux" ];
  };
})
