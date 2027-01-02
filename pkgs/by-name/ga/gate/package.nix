{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "gate";
  version = "0.84.17";

  src = fetchFromGitHub {
    owner = "minekube";
    repo = "gate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FxHy6dxu8g6pI6OVFlsOFRLNuoaNGHR1/iGou0mk4EI=";
  };

  # go mod vendor fails on geyserlite and vialite: their optional //go:embed assets
  # (behind the geyserlite_embed and vialite_embed build tags) aren't in the modules
  proxyVendor = true;
  vendorHash = "sha256-WrR6PxxQFjO9F01JpdxweRmPFYGwqzgyY9UKVOVgBFk=";

  ldflags = [
    "-s"
    "-w"
    "-X go.minekube.com/gate/pkg/version.Version=${finalAttrs.version}"
  ];

  # tests bind UDP ports
  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      # these tests of upstream's CI and release scripts create helper scripts with a
      # /usr/bin/env shebang, which doesn't exist in the sandbox
      skippedTests = [
        "TestLintWrapperSelfTestRuns"
        "TestPublishImagesFailsClosedOnANonTransientFailure"
        "TestPublishImagesRetriesOnlyTheRegistryReadAfterWriteRace"
        "TestPublishImagesRetryIsBounded"
        "TestVerifyPublishedImagesIsFailClosed"
      ];
    in
    [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

  # this test requires network access, therefore it should not be run
  preCheck = ''
    rm ./pkg/edition/bedrock/geyser/managed/download_test.go
  '';

  excludedPackages = [ ".web" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "High-Performance, Low-Memory, Lightweight, Extensible Minecraft Reverse Proxy";
    longDescription = ''
      Gate is an extensible, high performant & paralleled Minecraft proxy server
      with scalability, flexibility & excellent server version support - written in Go
      and ready for the cloud!
    '';
    homepage = "https://github.com/minekube/gate";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ XBagon ];
    mainProgram = "gate";
  };
})
