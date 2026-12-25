{
  lib,
  fetchFromGitHub,
  stdenv,
  rustPlatform,
  perl,
  pkg-config,
  aws-lc,
  openssl,
  sqlcipher,
  dbus,
  udev,
  cacert,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fnox";
  version = "1.51.0";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "fnox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rbv8yGCTKhWk1qIurnaGGNzkeMDYtk6DH1SRHJDWTnI=";
  };

  cargoHash = "sha256-ivzL0GCeZq7IMn3UCeGH296cZf3hwqeoFLEm9M2jveQ=";

  nativeBuildInputs = [
    perl
    pkg-config
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlcipher
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    udev
  ];

  nativeCheckInputs = [
    cacert
    gitMinimal
  ];

  env = {
    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
    OPENSSL_NO_VENDOR = 1;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  checkFlags = [
    # requires a D-Bus session unavailable in the sandbox
    "--skip=providers::keychain::tests::test_keychain_set_and_get"
  ];

  meta = {
    description = "Flexible secret management tool supporting multiple providers and encryption methods";
    homepage = "https://github.com/jdx/fnox";
    changelog = "https://github.com/jdx/fnox/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      tiptenbrink
      Br1ght0ne
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
