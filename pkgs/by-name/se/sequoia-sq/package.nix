{
  fetchFromGitLab,
  lib,
  nix-update-script,
  rustPlatform,
  pkg-config,
  aws-lc,
  capnproto,
  installShellFiles,
  openssl,
  cacert,
  sqlite,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sequoia-sq";
  version = "1.5.1";

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-sq";
    tag = "sequoia-sq/v${finalAttrs.version}";
    hash = "sha256-HZQ3/VOuDqwknlyV/hLuQOnEdUtGgx5EnpSxl8UczzE=";
  };

  cargoHash = "sha256-8endDRd0t/EoFek6R2Gmgr1fkIfcCQbV3SbZJpanqI4=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    capnproto
    installShellFiles
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
  ];

  # Disable Nettle in favor of OpenSSL's PQC support
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "crypto-openssl"
    "dane-client"
  ];

  # Needed for tests to be able to create a ~/.local/share/sequoia directory
  # Needed for avoiding "OpenSSL error" since 1.2.0
  preCheck = ''
    export HOME=$(mktemp -d)
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
  '';

  env.ASSET_OUT_DIR = "target";

  # key store daemon binds a loopback socket
  __darwinAllowLocalNetworking = true;

  # Had to disable checks and installchecks on rust 1.100 untils fixed upstream:
  #   https://gitlab.com/sequoia-pgp/sequoia-sq/-/work_items/677
  doCheck = false;
  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  postInstall = ''
    installManPage tool/${finalAttrs.env.ASSET_OUT_DIR}/man-pages/*.*
    installShellCompletion \
      --cmd sq \
      --bash tool/${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/sq.bash \
      --fish tool/${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/sq.fish \
      --zsh tool/${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/_sq
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=sequoia-sq/v(.*)" ];
  };

  meta = {
    description = "Command line application exposing a useful set of OpenPGP functionality for common tasks";
    homepage = "https://sequoia-pgp.org/";
    changelog = "https://gitlab.com/sequoia-pgp/sequoia-sq/-/blob/${finalAttrs.src.tag}/tool/NEWS";
    license = lib.licenses.lgpl2Plus;
    maintainers = with lib.maintainers; [
      doronbehar
      dvn0
      anish
    ];
    mainProgram = "sq";
  };
})
