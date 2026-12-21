{
  stdenv,
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "desync";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "folbricht";
    repo = "desync";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pdeqLoXrdCqt3Qy0Bdfbd4K67T401XW1JFwgMTIQHq0=";
  };

  vendorHash = "sha256-oCZ31aii9HFbhSJpaNibKUIsINMadElUmUCYpa6z8KM=";

  ldflags = [ "-X main.version=${finalAttrs.src.tag}" ];

  nativeBuildInputs = [ installShellFiles ];

  # required for TestHTTPHandlerReadWrite and other tests
  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      skippedTests = [
        # "An error is expected but got nil" on btrfs/XFS, see folbricht/desync#469
        "TestExtractWithInvalidSeeds/extract_with_corrupted_blob1_seed_and_a_valid_seed"
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        # sendfile(2) does not work with __darwinAllowLocalNetworking, see NixOS/nix#16632
        "TestExtractAdaptiveConcurrency"
        "TestExtractAdaptiveNextToFixedStore"
        "TestS3StoreGetChunk/fail"
        "TestS3StoreGetChunk/recover"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd desync \
      --bash <($out/bin/desync completion bash) \
      --fish <($out/bin/desync completion fish) \
      --zsh <($out/bin/desync completion zsh)

    mkdir -p $out/share/man/man1
    $out/bin/desync manpage --section 1 $out/share/man/man1
  '';

  meta = {
    description = "Content-addressed binary distribution system";
    mainProgram = "desync";
    longDescription = "An alternate implementation of the casync protocol and storage mechanism with a focus on production-readiness";
    homepage = "https://github.com/folbricht/desync";
    changelog = "https://github.com/folbricht/desync/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ matshch ];
  };
})
