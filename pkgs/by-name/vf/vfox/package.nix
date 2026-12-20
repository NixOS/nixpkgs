{
  lib,
  buildGoModule,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
  nix-update-script,
  bashInteractive,
  zsh,
}:

buildGoModule (finalAttrs: {
  pname = "vfox";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "version-fox";
    repo = "vfox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iymqWnlL0AF3k6F0sgQmkemJVBeuVG2lHjGpBB2zpKQ=";
  };

  vendorHash = "sha256-NjvIGzdpPVSlLkUVebB8bh1IFbyImnJ1KcAtiIxZWFQ=";

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    bashInteractive
    writableTmpDirAsHomeHook
    zsh
  ];

  checkFlags =
    let
      skippedTests = [
        # need network
        "TestGetRequest"
        "TestHeadRequest"
        "TestDownloadFile"
        # chmod with setgid/setuid bits is not permitted in the sandbox
        "TestMigrateCrossDevicePreservesSpecialDirModeBits"
        "TestMigrateCrossDevicePreservesOwnerAndDropsSetuidOnChownFailure"
        "TestMigrateCreatedDestRootPreservesOwnerGroupAndMode"
        "TestMigrateResumedCreatedDestAppliesOldRootSettingsAtFinish"
        "TestMigrateCrossDeviceKeepsDestAndCopiedDirsOwnerOnlyWhileCopying"
        "TestMigrateResumedCreatedDestAppliesModeAndACLAfterFailedRerun"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  preCheck = ''
    export CI=1
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Extendable version manager";
    homepage = "https://github.com/version-fox/vfox";
    changelog = "https://github.com/version-fox/vfox/releases/tag/v${finalAttrs.version}";
    mainProgram = "vfox";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
