{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  protobuf,
  aws-lc,
  openssl,
  sqlite,
  zlib,
  zstd,
  cacert,
  testers,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cashu-cdk";
  version = "0.18.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cashubtc";
    repo = "cdk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pdigSS2S0Z1yh5pYzO5+Fgn1xNcA5WKq2hRqENXoroA=";
  };

  cargoHash = "sha256-uYK+KhoDEzZVkleoUvtc17f3QOiLZ1zUkXwDDp3Ga7M=";

  cargoBuildFlags = [
    "--package=cdk-cli"
    "--package=cdk-mintd"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
    zlib
    zstd
  ];

  nativeCheckInputs = [ cacert ];

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    PROTOC = lib.getExe protobuf;
    PROTOC_INCLUDE = "${protobuf}/include";
  };

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      cdk-cli = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "cdk-cli --version";
      };
      cdk-mintd = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "cdk-mintd --version";
      };
    };
  };

  meta = {
    description = "Cashu wallet CLI and mint daemon";
    homepage = "https://github.com/cashubtc/cdk";
    changelog = "https://github.com/cashubtc/cdk/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ prusnak ];
    mainProgram = "cdk-cli";
  };
})
