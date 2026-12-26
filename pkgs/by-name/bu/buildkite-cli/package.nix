{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  python3,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "buildkite-cli";
  version = "3.78.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "buildkite";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-p1WHYY6jRgJPktfz8yj9CJG2CCEai03mxtVgsZN4Yzc=";
  };

  vendorHash = "sha256-JNviQcRXjg3t6OrFs55sZAqSi9cizqPCtehLQAKOy3U=";

  # CI release script tests requiring mise; Go's `./...` ignores dot-directories.
  excludedPackages = [ ".buildkite" ];

  ldflags = [
    "-s"
    "-X github.com/buildkite/cli/v3/cmd/version.Version=${finalAttrs.version}"
  ];

  nativeCheckInputs = [
    gitMinimal
    python3
    writableTmpDirAsHomeHook
  ];

  checkFlags =
    let
      skippedTests = [
        # Require internet access
        "TestConversionAPIEndpoint"

        # Requires a git repository (which is removed by nix after fetching the source)
        "TestResolvePipelinesFromPath"
        "TestPreflightCmd_Run"
        "TestSnapshotContext_CancelsPush"

        # Walks the repo root for *.graphql files and picks up Nix's generated vendor/ directory
        "TestOperationsMatchSchema"

        # pkg/keyring's credentialLockDirectory() resolves the OS account database home dir
        # (bypassing HOME), which is not a writable uid-owned directory in the Nix sandbox
        "TestApiRefreshesExpiredToken"
        "TestConfigureExplicitEmptyOrganization"
        "TestConfigureOrganizationEnvironment"
        "TestConfigurePreservesOrganizationCase"
        "TestConfigureTokenReuse"
        "TestConfigureWithCredentials"
        "TestCredentialLockCancelsNestedStorageWait"
        "TestCredentialLockEnvironmentIdentity"
        "TestCredentialLockReloadsBackendPreference"
        "TestCredentialLockRereadsKeychainChangedByAnotherProcess"
        "TestCredentialMutationProcesses"
        "TestDeprecatedCommandsHiddenAndWarn/configure_warns_on_stderr"
        "TestGraphQLSameOriginRedirect"
        "TestInspectTokenReturnsFinalResponseCredentialAfterRefresh"
        "TestLoginCmdRunDeviceFlow"
        "TestLoginCmdRunWithTokenCredentialStoreFlagOverridesEnv"
        "TestLoginCmdRunWithTokenUsesCredentialStoreEnv"
        "TestLoginCmdRunWithTokenUsesCredentialStoreEnvWhenFlagOmitted"
        "TestLoginSelectsOrgInUserConfigInsideGitRepo"
        "TestOrganizationCredentialRefresh"
        "TestPersistOAuthLogin"
        "TestRefreshOnlyForAuthenticatedAPIOrigins"
        "TestRefreshPersistenceCancellation"
        "TestRefreshProcess"
        "TestRefreshTransport_CompareAfterLock_SkipsRedundantRefresh"
        "TestRefreshTransport_ConcurrentRequestsOnlyRefreshOnce"
        "TestRefreshTransport_DoesNotDeleteRefreshTokenOnTransientError"
        "TestRefreshTransport_InvalidGrantRotationHandling"
        "TestRefreshTransport_NoRefreshToken_PassesThrough401"
        "TestRefreshTransport_RotatedRefreshTokenStoreFailureReturnsError"
        "TestRefreshTransport_UnwritableCredentialStoreDoesNotExchangeRefreshToken"
      ];
    in
    [
      "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$"
    ];

  __darwinAllowLocalNetworking = true;

  postInstall = ''
    mv $out/bin/cli $out/bin/bk
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line interface for Buildkite";
    homepage = "https://github.com/buildkite/cli";
    changelog = "https://github.com/buildkite/cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      groodt
      mfairley
    ];
    mainProgram = "bk";
  };
})
