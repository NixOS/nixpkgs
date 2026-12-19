{
  lib,
  stdenv,
  fetchCrate,
  installShellFiles,
  libmysqlclient,
  libpq,
  nix-update-script,
  openssl,
  pkg-config,
  rustPlatform,
  sqlite,
  versionCheckHook,
  zlib,
  sqliteSupport ? true,
  postgresqlSupport ? true,
  mysqlSupport ? true,
  mariadbSupport ? true,
}:

assert lib.assertMsg (lib.elem true [
  postgresqlSupport
  mysqlSupport
  mariadbSupport
  sqliteSupport
]) "support for at least one database must be enabled";

let
  # the mariadb backend links the same client library as the mysql one
  mysqlClientSupport = mysqlSupport || mariadbSupport;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "diesel-cli";
  version = "2.4.1";

  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) version;
    crateName = "diesel_cli";
    hash = "sha256-lxXdIEiNevjIwhtp/7JsPC58ZaWMOLkjBfmmj+rIh50=";
  };

  cargoHash = "sha256-9lV7uk3X/NkowRcMb0ukXDWDvdKB5G/C9Q0YVgtlKsI=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optional sqliteSupport sqlite
  ++ lib.optional postgresqlSupport libpq
  ++ lib.optionals mysqlClientSupport [
    libmysqlclient
    zlib
  ];

  buildNoDefaultFeatures = true;
  buildFeatures =
    lib.optional sqliteSupport "sqlite"
    ++ lib.optional postgresqlSupport "postgres"
    ++ lib.optional mysqlSupport "mysql"
    ++ lib.optional mariadbSupport "mariadb";

  checkFlags = [
    # all of these require a live database to be running
    # `DATABASE_URL must be set in order to run tests: NotPresent`
    "--skip=infer_schema_internals::information_schema::tests::get_primary_keys_only_includes_primary_key"
    "--skip=infer_schema_internals::information_schema::tests::load_table_names_loads_from_custom_schema"
    "--skip=infer_schema_internals::information_schema::tests::load_table_names_loads_from_public_schema_if_none_given"
    "--skip=infer_schema_internals::information_schema::tests::load_table_names_output_is_ordered"
    "--skip=infer_schema_internals::information_schema::tests::skip_views"
    "--skip=infer_schema_internals::mysql::test::get_table_data_loads_column_information"
    "--skip=infer_schema_internals::mysql::test::gets_table_comment"
    "--skip=infer_schema_internals::pg::test::get_foreign_keys_loads_foreign_keys"
    "--skip=infer_schema_internals::pg::test::get_foreign_keys_loads_foreign_keys_with_same_name"
    "--skip=infer_schema_internals::pg::test::get_table_data_loads_column_information"
    "--skip=infer_schema_internals::pg::test::gets_table_comment"
  ];
  cargoCheckFeatures = finalAttrs.buildFeatures;

  # Tests currently fail due to *many* duplicate definition errors
  doCheck = false;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd diesel \
      --bash <($out/bin/diesel completions bash) \
      --fish <($out/bin/diesel completions fish) \
      --zsh <($out/bin/diesel completions zsh)
  '';

  # Fix the build with mariadb, which otherwise shows "error adding symbols:
  # DSO missing from command line" errors for libz and libssl.
  env.NIX_LDFLAGS = lib.optionalString mysqlClientSupport "-lz -lssl -lcrypto";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Database tool for working with Rust projects that use Diesel";
    homepage = "https://diesel.rs";
    changelog = "https://github.com/diesel-rs/diesel/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ getchoo ];
    mainProgram = "diesel";
  };
})
