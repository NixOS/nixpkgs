{
  lib,
  fetchFromGitLab,
  openssl,
  nix-update-script,
  rustPlatform,
  pkg-config,
  installShellFiles,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sequoia-sqv";
  version = "1.6.0";

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-sqv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IkI8TJi3g0Go4TjYTo/OhpQi090lsGpMISt5KC0KNMc=";
  };

  cargoHash = "sha256-lhlTEjQGEXnh76ek7XRSCLnou4FgV+Mr8Hiaflo3XfI=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    installShellFiles
  ];

  buildInputs = [
    openssl
  ];

  # Disable Nettle in favor of OpenSSL's PQC support
  buildNoDefaultFeatures = true;
  buildFeatures = [ "crypto-openssl" ];

  env.ASSET_OUT_DIR = "target";

  postInstall = ''
    installManPage ${finalAttrs.env.ASSET_OUT_DIR}/man-pages/sqv.1
    installShellCompletion --cmd sqv \
      --zsh ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/_sqv \
      --bash ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/sqv.bash \
      --fish ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/sqv.fish
  '';

  doCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line OpenPGP signature verification tool";
    homepage = "https://docs.sequoia-pgp.org/sqv/";
    changelog = "https://gitlab.com/sequoia-pgp/sequoia-sqv/-/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ doronbehar ];
    mainProgram = "sqv";
  };
})
