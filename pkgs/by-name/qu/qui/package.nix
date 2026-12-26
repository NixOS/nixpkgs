{
  buildGoModule,
  fetchFromGitHub,
  fetchPnpmDeps,
  lib,
  nix-update-script,
  nixosTests,
  nodejs-slim_24,
  pnpmBuildHook,
  pnpmConfigHook,
  pnpm_12,
  stdenvNoCC,
  versionCheckHook,
}:
let
  nodejs-slim = nodejs-slim_24;
  pnpm = pnpm_12.override { inherit nodejs-slim; };
in
buildGoModule (finalAttrs: {
  pname = "qui";
  version = "1.40.0";
  src = fetchFromGitHub {
    owner = "autobrr";
    repo = "qui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bybE2vD3jQovqzqtSsBGr1Mu4jaj/KfZh+3WS4APAzs=";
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
      ]
      # Creates a symlink differing only in case, which fails on case-insensitive filesystems
      ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [
        "TestExecuteScan_KeepsFilesOfAPeerBehindASymlink/local,_peer_spells_the_scan_root_in_another_case"
      ];
    in
    [ "-skip=^${lib.join "$|^" skippedTests}$" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # Required for tests on Darwin
  __darwinAllowLocalNetworking = true;

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--subpackage=web" ]; };
    tests = { inherit (nixosTests) qui; };
    web = stdenvNoCC.mkDerivation (finalAttrs': {
      pname = "${finalAttrs.pname}-web";
      inherit (finalAttrs) src version;

      nativeBuildInputs = [
        nodejs-slim
        pnpm
        pnpmBuildHook
        pnpmConfigHook
      ];

      sourceRoot = "${finalAttrs'.src.name}/web";

      pnpmDeps = fetchPnpmDeps {
        inherit (finalAttrs')
          pname
          version
          src
          sourceRoot
          ;
        inherit pnpm;
        fetcherVersion = 5;
        hash = "sha256-VsJWmFEbAerhLVG9vSRr67vuUseR6I0pNW+5sJCfnv0=";
      };

      installPhase = ''
        runHook preInstall
        cp -r dist "$out"
        runHook postInstall
      '';

      doCheck = true;
      checkPhase = ''
        runHook preCheck
        pnpm test
        runHook postCheck
      '';
    });
  };

  meta = {
    description = "qBittorrent web UI for multiple instances, with workflow automation and cross-seeding";
    license = lib.licenses.gpl2Plus;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    homepage = "https://getqui.com";
    changelog = "https://github.com/autobrr/qui/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [
      pta2002
      AAAAAASomeThingsFailToEvaluate
      connor-grady
    ];
    mainProgram = "qui";
    platforms = with lib.platforms; darwin ++ freebsd ++ linux;
  };
})
