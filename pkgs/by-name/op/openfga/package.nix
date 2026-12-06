{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
  nixosTests,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "openfga";
  version = "1.23.0";

  src = fetchFromGitHub {
    owner = "openfga";
    repo = "openfga";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LCFPfmdg2YWHn9xtyjoTi8+o0Y/5rZ2FqTahNcB1wr0=";
  };

  vendorHash = "sha256-O7hh2FGNg0uf0HlDOEqh4joidAYBcOiwhoCuOkIWrn8=";

  __structuredAttrs = true;

  nativeBuildInputs = [ installShellFiles ];

  ldflags =
    let
      buildInfoPkg = "github.com/openfga/openfga/internal/build";
    in
    [
      "-s"
      "-w"
      "-X ${buildInfoPkg}.Version=${finalAttrs.version}"
      "-X ${buildInfoPkg}.Commit=${finalAttrs.version}"
      "-X ${buildInfoPkg}.Date=19700101"
    ];

  # tests that start mysql and postgres containers through docker
  excludedPackages = [
    "pkg/storage/mysql"
    "pkg/storage/postgres"
  ];

  checkFlags =
    let
      skippedTests = [
        "TestCheckMySQL"
        "TestCheckPostgres"
        "TestContainerLifecycle_PullAndExec"
        "TestExecCommand_Fail"
        "TestListObjectsMySQL"
        "TestListObjectsPostgres"
        "TestListUsersMySQL"
        "TestListUsersPostgres"
        "TestMatrixMysql"
        "TestMatrixPostgres"
        "TestMigrateCommandRollbacks"
        "TestPullImage"
        "TestReleasesConnections"
        "TestServerMetricsReporting"
        "TestServerNotReadyDueToDatastoreRevision"
        "TestServerWithMySQLDatastore"
        "TestServerWithMySQLDatastoreAndExplicitCredentials"
        "TestServerWithPostgresDatastore"
        "TestServerWithPostgresDatastoreAndExplicitCredentials"
        "TestValidationResult"
      ];
    in
    [ "-skip=^(${lib.concatStringsSep "|" skippedTests})$" ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd openfga \
      --bash <($out/bin/openfga completion bash) \
      --fish <($out/bin/openfga completion fish) \
      --zsh <($out/bin/openfga completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru = {
    tests = { inherit (nixosTests) openfga; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "High performance and flexible authorization/permission engine built for developers and inspired by Google Zanzibar";
    changelog = "https://github.com/openfga/openfga/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://openfga.dev/";
    license = lib.licenses.asl20;
    mainProgram = "openfga";
    maintainers = with lib.maintainers; [
      jlesquembre
      anish
    ];
  };
})
