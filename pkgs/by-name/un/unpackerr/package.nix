{
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
  nixosTests,
  nodejs_26,
  versionCheckHook,
}:
let
  nodejs = nodejs_26;
in
buildGoModule (finalAttrs: {
  pname = "unpackerr";
  version = "1.1.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Unpackerr";
    repo = "unpackerr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ItwWNOUgU7LuKwPORcMKxLvJU82kPiJqDPKCGEN9uRY=";
  };

  vendorHash = "sha256-2T5Zb9EuSXyb1oE/qU5MREESOfXF96QFGkBIKKLtfkQ=";

  postConfigure = ''
    cp -rT ${finalAttrs.passthru.frontend} frontend/dist
  '';

  excludedPackages = [ "init/config" ];

  ldflags = [
    "-s"
    "-X 'golift.io/version.Branch=${finalAttrs.version} [nixpkgs]'"
    "-X golift.io/version.BuildUser=nixpkgs"
    "-X golift.io/version.Version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      # https://github.com/Unpackerr/unpackerr/pull/977
      skippedTests = [
        "TestExtractCompletedDownloadQueuesWhenRARSetCompletes"
        "TestExtractCompletedDownloadRetryQueuesWholeRAR"
        "TestExtractCompletedDownloadRetryWaitsOnShortRAR"
        "TestRescanExtractsLateRARSet"
      ];
    in
    [ "-skip=^${lib.join "$|^" skippedTests}$" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    frontend = buildNpmPackage {
      pname = "${finalAttrs.pname}-frontend";
      inherit (finalAttrs) version src;
      inherit nodejs;
      __structuredAttrs = true;
      sourceRoot = "${finalAttrs.src.name}/frontend";
      npmDepsHash = "sha256-DZor84qyD8xUT8kkxM6/jztXT5qXu53he56txh6Okeg=";
      doCheck = true;
      checkPhase = ''
        runHook preCheck
        npm test
        runHook postCheck
      '';
      installPhase = ''
        runHook preInstall
        cp -r dist "$out"
        runHook postInstall
      '';
    };

    tests = { inherit (nixosTests) unpackerr; };

    updateScript = nix-update-script { extraArgs = [ "--subpackage=frontend" ]; };
  };

  meta = {
    description = "Extracts downloads so Radarr, Sonarr, Lidarr or Readarr may import them";
    homepage = "https://unpackerr.zip";
    changelog = "https://github.com/Unpackerr/unpackerr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [ connor-grady ];
    mainProgram = "unpackerr";
  };
})
