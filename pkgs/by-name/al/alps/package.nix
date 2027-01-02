{
  lib,
  stdenv,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  nixosTests,
  util-linux,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "alps";
  version = "1.5.5";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "migadu";
    repo = "alps";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5GsSy89+dpFdqhPPC739llVZoypliPCsYOkXk58wRrk=";
  };

  postPatch = ''
    substituteInPlace dist/alps.service \
      --replace-fail /usr/local/bin "$out/bin" \
      --replace-fail /bin/kill "${lib.getExe' util-linux "kill"}"

    rm -r frontend/dist
    cp -r ${finalAttrs.passthru.frontend} frontend/dist
  '';

  vendorHash = "sha256-5YXbKhJ4JZXAdh4/RgRG+XO+iHHXQB2FWMYKZRiBlp4=";

  subPackages = [ "cmd/alps" ];

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  checkFlags =
    let
      skippedDarwinTests = [
        # pledgePaths stats /etc, which fails with EPERM in the Darwin sandbox
        "TestPledgeKeepsTheLogVisibleFromTheFirstUnveil"
        "TestPledgeLogPathUsesRealNames"
        "TestPledgeNeedsATempDirectoryBelowRoot"
        "TestPledgeZoneSourcesAreReadOnly"
        "TestPledgeOnlyReadsAssetsOfLoadedPlugins"
        "TestPledgeChecksLinksEvenWhenAssetsAreMissing"
      ];
    in
    lib.optionals stdenv.hostPlatform.isDarwin [
      "-skip=^${lib.concatStringsSep "$|^" skippedDarwinTests}$"
    ];

  postInstall = ''
    install -Dm644 -t "$out/lib/systemd/system/" dist/alps.service
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";

  passthru = {
    frontend = buildNpmPackage (finalAttrs': {
      pname = "${finalAttrs.pname}-frontend";
      inherit (finalAttrs) version src;
      sourceRoot = "${finalAttrs'.src.name}/frontend";

      npmDepsHash = "sha256-7SoaHOqs1dh6Dd4OEH2XA2qPytfY8czFJX152EljW0I=";

      postPatch = ''
        rm -r dist
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r dist/. "$out"

        runHook postInstall
      '';
    });
    tests = { inherit (nixosTests) alps; };
    updateScript = nix-update-script { extraArgs = [ "--subpackage=frontend" ]; };
  };

  meta = {
    description = "Simple and extensible webmail";
    homepage = "https://github.com/migadu/alps";
    downloadPage = "https://github.com/migadu/alps/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      booklearner
      madonius
      hmenke
      prince213
    ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "alps";
  };
})
