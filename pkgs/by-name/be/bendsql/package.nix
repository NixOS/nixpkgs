{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  sqlite,
  zstd,
  versionCheckHook,
  nix-update-script,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "bendsql";
  version = "0.35.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-75HMJUTlhPsrEsnm5Fr2dVaL3jbFcXn4q5OUdMz2zs4=";
  };

  cargoHash = "sha256-Yb+6oFqzScUzpyXeVkLnxMBaokwV1ecCUQQo1HZ8kLI=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    sqlite
    zstd
  ];

  env = {
    BENDSQL_BUILD_INFO = "nixpkgs";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
  };

  postPatch = ''
    substituteInPlace build.rs \
      --replace-fail "BuildBuilder::default().build_timestamp(true).build()?" \
                     "BuildBuilder::default().build_timestamp(false).build()?"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "bendsql --version";
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Native command-line client for Databend";
    mainProgram = "bendsql";
    homepage = "https://github.com/databendlabs/bendsql";
    changelog = "https://github.com/databendlabs/bendsql/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mnixry ];
  };
})
