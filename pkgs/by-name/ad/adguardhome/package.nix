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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.0";
=======
<<<<<<< HEAD
  version = "1.0.0";
=======
  version = "1.0.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.0.2";
=======
  version = "1.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromGitHub {
    owner = "AdguardTeam";
    repo = "AdGuardHome";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-+pn+0OEk9CR3HdMvxtpAUId2ivzZWTHVuDO6gfCGGOw=";
  };

  vendorHash = "sha256-J9MjRREeFe3NI9jmECaZ6rqRIRwDx2PfcgirJOPx084=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-IM+deFWD0cVLJr8koiKY0lMaVLLaSRoahCLuwDiqJ+0=";
  };

  vendorHash = "sha256-gGU1FQtC/nfOY49xvRKLw0pR/Wm4J5E4+syCjqITLgE=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-+pn+0OEk9CR3HdMvxtpAUId2ivzZWTHVuDO6gfCGGOw=";
  };

  vendorHash = "sha256-J9MjRREeFe3NI9jmECaZ6rqRIRwDx2PfcgirJOPx084=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  dashboard = buildNpmPackage {
    inherit (finalAttrs) src version;
    pname = "adguardhome-dashboard";
    postPatch = ''
      cd client_v2
    '';
<<<<<<< HEAD
<<<<<<< HEAD
    npmDepsHash = "sha256-PV5G1DOOk1Q2dJNfBp9uEeRIFHyUBpf8Un9X8AX9Ro8=";
=======
<<<<<<< HEAD
    npmDepsHash = "sha256-PV5G1DOOk1Q2dJNfBp9uEeRIFHyUBpf8Un9X8AX9Ro8=";
=======
    npmDepsHash = "sha256-3RV0lfhXBRSY6NkRMFdXa9On0UT3+NXYbiQs520ny4U=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    npmDepsHash = "sha256-3RV0lfhXBRSY6NkRMFdXa9On0UT3+NXYbiQs520ny4U=";
=======
    npmDepsHash = "sha256-PV5G1DOOk1Q2dJNfBp9uEeRIFHyUBpf8Un9X8AX9Ro8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    schema_version = 34;
=======
<<<<<<< HEAD
    schema_version = 34;
=======
    schema_version = 35;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    schema_version = 35;
=======
    schema_version = 34;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
