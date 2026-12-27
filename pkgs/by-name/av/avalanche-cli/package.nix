{
  lib,
  blst,
  libusb1,
  stdenv,
  buildPackages,
  buildGoModule,
  darwin,
  fetchFromGitHub,
  versionCheckHook,
  installShellFiles,
  makeWrapper,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "avalanche-cli";
  version = "1.9.7";

  src = fetchFromGitHub {
    owner = "ava-labs";
    repo = "avalanche-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7ZNYO3SU+s6+VAq0h3EJHgUxAZ4BScbSlQwswKYQzqQ=";
  };

  proxyVendor = true;
  vendorHash = "sha256-BNb3zifYaCkxiEoGnG8p0Z5gYtsdYIm22quvweFo0Jk=";

  env = {
    # Fix error: 'Caught SIGILL in blst_cgo_init'
    # https://github.com/bnb-chain/bsc/issues/1521
    CGO_CFLAGS = "-O -D__BLST_PORTABLE__";
    CGO_CFLAGS_ALLOW = "-O -D__BLST_PORTABLE__";

    # The bundled avalanchego version panics decoding genesis checkpoints with Go 1.27's JSON implementation.
    GOEXPERIMENT = "nojsonv2";
  };

  ldflags = [
    "-s"
    "-X=github.com/ava-labs/avalanche-cli/cmd.Version=${finalAttrs.version}"
  ];

  buildInputs = [
    blst
    libusb1
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
    writableTmpDirAsHomeHook
  ];

  patches = [ ./skip_min_version_check.patch ];

  postInstall =
    let
      exe =
        if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
          "$out/bin/avalanche"
        else
          lib.getExe buildPackages.avalanche-cli;
    in
    ''
      mv $out/bin/avalanche-cli $out/bin/avalanche
      wrapProgram $out/bin/avalanche --add-flags "--skip-update-check"

      mkdir $HOME/.avalanche-cli
      echo "{ }" > $HOME/.avalanche-cli/config.json

      installShellCompletion --cmd avalanche \
        --bash <(${exe} completion bash) \
        --fish <(${exe} completion fish) \
        --zsh <(${exe} completion zsh)
    '';

  excludedPackages = [ "tests/e2e" ];

  # TestFindByRunningProcess uses ps on Darwin.
  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isDarwin [ darwin.ps ];

  checkFlags =
    let
      skippedTests = [
        # These tests contact GitHub or Google.
        "TestRequestURL"
        "TestValidateURL"
        "TestValidateRepoBranch"
        "TestValidateRepoFile"
        "TestCaptureURLWithMonkeyPatch"
        "TestCaptureRepoBranchWithMonkeyPatch"
        "TestCaptureRepoFileWithMonkeyPatch"
      ]
      # TestHost starts an SSH server on a fixed port and writes to /tmp.
      ++ lib.optional stdenv.hostPlatform.isDarwin "TestHost";
    in
    [ "-skip=^(${lib.concatStringsSep "|" skippedTests})$" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Command line tool that gives developers access to everything Avalanche";
    homepage = "https://github.com/ava-labs/avalanche-cli";
    changelog = "https://github.com/ava-labs/avalanche-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.unfreeRedistributable;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "avalanche";
  };
})
