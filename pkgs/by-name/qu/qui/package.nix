{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  stdenvNoCC,
  nixosTests,
  nix-update-script,
  nodejs,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
buildGo127Module (finalAttrs: {
  pname = "qui";
  version = "1.39.0";
  src = fetchFromGitHub {
    owner = "autobrr";
    repo = "qui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-32/OOLeD8y/Qc42OSbwhD/Et1t7vWJzUJ3Y77YEezpk=";
  };

  qui-web = stdenvNoCC.mkDerivation (finalAttrs': {
    pname = "${finalAttrs.pname}-web";
    inherit (finalAttrs) src version;

    nativeBuildInputs = [
      nodejs
      pnpmConfigHook
      pnpm_11
    ];

    sourceRoot = "${finalAttrs.src.name}/web";

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs')
        pname
        version
        src
        sourceRoot
        ;
      pnpm = pnpm_11;
      fetcherVersion = 4;
      hash = "sha256-8cJSVX/9PISOxoPgWChzj8vm/NSzbBsTZEc7t//Ue7g=";
    };

    postBuild = ''
      pnpm run build
    '';

    installPhase = ''
      cp -r dist $out
    '';
  });

  vendorHash = "sha256-K7JiV/R0RENiT7wcMLF5QiLUdGd1RxmYkfnOy9zcXJk=";

  preBuild = ''
    cp -r ${finalAttrs.qui-web}/* web/dist
  '';

  excludedPackages = [
    "internal/automationsgen"
    "internal/testutil/fakebrrbin/serve"
    "internal/testutil/postgres"
    "scripts"
  ];

  ldflags = [
    "-X github.com/autobrr/qui/internal/buildinfo.Version=${finalAttrs.version}"
    "-X main.PolarOrgID="
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  # some season-pack tests use non-existent source paths (e.g. /media/...) and
  # assert on a same-filesystem check that resolves them up to /. go's
  # t.TempDir honours $TMPDIR, which defaults to /build. so just point it to
  # something sane. We use realpath, because on macOS it's symliked to
  # /private/tmp during the build, and tests were failing when comparing
  # non-resolved paths to resolved paths.
  preCheck = ''
    export TMPDIR="$(realpath /tmp)"
  '';

  checkFlags =
    let
      # The capture tests find go-qbittorrent's fixtures with `go list -m`,
      # which reports no module directory in vendor mode.
      skippedTests = [
        "TestCapabilityTableMatchesCaptures"
        "TestCategoryAndTagRulesMatchQBittorrent"
        "TestStatusRuleMatchesQBittorrent"
      ];
    in
    [ "-skip=^${lib.join "$|^" skippedTests}$" ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  # Required for tests on Darwin
  __darwinAllowLocalNetworking = true;

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "qui-web"
      ];
    };
    tests.testService = nixosTests.qui;
  };

  meta = {
    description = "Modern alternative webUI for qBittorrent, with multi-instance support";
    license = lib.licenses.gpl2Plus;
    homepage = "https://github.com/autobrr/qui";
    changelog = "https://github.com/autobrr/qui/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      pta2002
      AAAAAASomeThingsFailToEvaluate
      connor-grady
    ];
    mainProgram = "qui";
    platforms = lib.platforms.unix;
  };
})
