{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGoModule,
  buildNpmPackage,
  nixosTests,
  testers,
}:

buildGoModule (finalAttrs: {
  pname = "adguardhome";
  version = "1.0.2";
  src = fetchFromGitHub {
    owner = "AdguardTeam";
    repo = "AdGuardHome";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IM+deFWD0cVLJr8koiKY0lMaVLLaSRoahCLuwDiqJ+0=";
  };

  vendorHash = "sha256-gGU1FQtC/nfOY49xvRKLw0pR/Wm4J5E4+syCjqITLgE=";

  dashboard = buildNpmPackage {
    inherit (finalAttrs) src version;
    pname = "adguardhome-dashboard";
    postPatch = ''
      cd client_v2
    '';
    npmDepsHash = "sha256-3RV0lfhXBRSY6NkRMFdXa9On0UT3+NXYbiQs520ny4U=";
    npmBuildScript = "build-prod";
    postBuild = ''
      mkdir -p $out/build/
      cp -r ../build/static/ $out/build/
    '';
  };

  preBuild = ''
    cp -r ${finalAttrs.dashboard}/build/static build
  '';

  ldflags = [
    "-s"
    "-w"
    "-X github.com/AdguardTeam/AdGuardHome/internal/version.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;
  __structuredAttrs = true;
  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin (
    let
      skippedTests = [
        "TestDoQServer"
        "TestWeekly_UnmarshalYAML/bad_time_zone"
        "TestWeekly_UnmarshalJSON/bad_time_zone"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ]
  );

  passthru = {
    updateScript = ./update.sh;
    schema_version = 35;
    tests.adguardhome = nixosTests.adguardhome;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://github.com/AdguardTeam/AdGuardHome";
    description = "Network-wide ads & trackers blocking DNS server";
    maintainers = with lib.maintainers; [
      numkem
      iagoq
      rhoriguchi
      baksa
    ];
    license = lib.licenses.gpl3Only;
    mainProgram = "AdGuardHome";
  };
})
