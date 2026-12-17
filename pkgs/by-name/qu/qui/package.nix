{
  buildGoModule,
  fetchFromGitHub,
  fetchPnpmDeps,
  lib,
  nix-update-script,
  nixosTests,
  nodejs,
  pnpmBuildHook,
  pnpmConfigHook,
  pnpm_11,
  stdenvNoCC,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "qui";
  version = "1.39.0";
  src = fetchFromGitHub {
    owner = "autobrr";
    repo = "qui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-32/OOLeD8y/Qc42OSbwhD/Et1t7vWJzUJ3Y77YEezpk=";
  };

  vendorHash = "sha256-K7JiV/R0RENiT7wcMLF5QiLUdGd1RxmYkfnOy9zcXJk=";

  preBuild = ''
    cp -rT ${finalAttrs.passthru.web} web/dist
  '';

  excludedPackages = [
    "internal/automationsgen"
    "internal/testutil/fakebrrbin/serve"
    "internal/testutil/postgres"
    "scripts"
  ];

  ldflags = [
    "-s"
    "-X github.com/autobrr/qui/internal/buildinfo.Version=${finalAttrs.version}"
  ];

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
    updateScript = nix-update-script { extraArgs = [ "--subpackage=web" ]; };
    tests.testService = nixosTests.qui;
    web = stdenvNoCC.mkDerivation (finalAttrs': {
      pname = "${finalAttrs.pname}-web";
      inherit (finalAttrs) src version;

      nativeBuildInputs = [
        nodejs
        pnpmBuildHook
        pnpmConfigHook
        pnpm_11
      ];

      sourceRoot = "${finalAttrs'.src.name}/web";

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

      installPhase = ''
        runHook preInstall
        cp -r dist "$out"
        runHook postInstall
      '';
    });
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
