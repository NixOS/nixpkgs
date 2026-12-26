{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
  installShellFiles,
  versionCheckHook,
  buildPackages,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "apko";
  version = "1.5.13";

  src = fetchFromGitHub {
    owner = "chainguard-dev";
    repo = "apko";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9Yu+gjuVAJ+NoUKBrJ3nJDpS//VL9PEqd35YdCn8rqo=";
    # populate values that require us to use git. By doing this in postFetch we
    # can delete .git afterwards and maintain better reproducibility of the src.
    leaveDotGit = true;
    postFetch = ''
      cd "$out"
      git rev-parse HEAD > $out/COMMIT
      # '0000-00-00T00:00:00Z'
      date -u -d "@$(git log -1 --pretty=%ct)" "+'%Y-%m-%dT%H:%M:%SZ'" > $out/SOURCE_DATE_EPOCH
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };
  vendorHash = "sha256-tl/tRpqeYU3oMFJOnaubLqYLAbv44ioYPDnhJ52TFlQ=";

  excludedPackages = [
    "internal/gen-jsonschema"
  ];

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X sigs.k8s.io/release-utils/version.gitVersion=v${finalAttrs.version}"
    "-X sigs.k8s.io/release-utils/version.gitTreeState=clean"
  ];

  # ldflags based on metadata from git and source
  preBuild = ''
    ldflags+=("-X sigs.k8s.io/release-utils/version.gitCommit=$(cat COMMIT)")
    ldflags+=("-X sigs.k8s.io/release-utils/version.buildDate=$(cat SOURCE_DATE_EPOCH)")
  '';

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  # skip tests on darwin due to some local networking failures
  # `__darwinAllowLocalNetworking = true;` wasn't sufficient for
  # aarch64 or x86_64
  doCheck = !stdenv.hostPlatform.isDarwin;
  preCheck = ''
    # some test data include SOURCE_DATE_EPOCH (which is different from our default)
    # and the default version info which we get by unsetting our ldflags
    export SOURCE_DATE_EPOCH=0
    unset ldflags
  '';

  checkFlags =
    let
      skippedTests = [
        # requires networking (apk.chainreg.biz and dl-cdn.alpinelinux.org)
        "TestInitDB_ChainguardDiscovery"
        "TestFetchPackage"
        "TestLock/apko-discover"
        # sandbox setuid/setgid restrictions
        "TestSpecialModeBits"
        "TestSeedOverride_SpecialModeBits"
        # chown to root fails with EINVAL in the sandbox, where uid 0 is unmapped
        "TestBuildCPIOCmd"
        "TestInstallRejectsControlCharactersInEntryName"
        "TestInstallRejectsControlCharactersByEntryType"
        "TestInstallAcceptsLegitimateEntryNames"
        "TestInstallFailureMakesTheInstanceRefuseFurtherInstalls"
        "TestSuccessfulInstallsDoNotPoisonTheInstance"
        "TestInstallAPKFilesModesOnDisk"
        "TestInstallSetuidBinary"
        "TestInstallPathRejectsUnrepresentableRootPermissions"
        "TestLchownDoesNotFollowSymlink"
        "TestLchownTrailingSlash"
        "TestMutatePermissionsRecursiveDoesNotFollowSymlinks"
        "TestMutatePermissionsRecursiveDanglingSymlink"
        "TestMutatePermissionsNonRecursiveFollowsSymlink"
        "TestMutatePermissionsRecursiveSymlinkPathIsFollowed"
      ];
    in
    [ "-skip=${lib.concatStringsSep "|" skippedTests}" ];

  postInstall =
    let
      apko =
        if stdenv.buildPlatform.canExecute stdenv.hostPlatform then
          placeholder "out"
        else
          buildPackages.apko;
    in
    ''
      installShellCompletion --cmd apko \
        --bash <(${apko}/bin/apko completion bash) \
        --fish <(${apko}/bin/apko completion fish) \
        --zsh <(${apko}/bin/apko completion zsh)
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    homepage = "https://apko.dev/";
    changelog = "https://github.com/chainguard-dev/apko/releases/tag/v${finalAttrs.version}";
    description = "Build OCI images using APK directly without Dockerfile";
    mainProgram = "apko";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      jk
      developer-guy
    ];
  };
})
