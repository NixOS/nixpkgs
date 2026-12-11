{
  lib,
  fetchFromGitHub,
  buildGoModule,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "lego";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.6.0";
=======
<<<<<<< HEAD
  version = "5.6.0";
=======
  version = "5.10.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.10.2";
=======
  version = "5.6.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "go-acme";
    repo = "lego";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-YC6rrsRjlKYllv60mWFMlTNp8OgPGDA4Wi9/ALknkRg=";
  };

  vendorHash = "sha256-S7aJVA1YvgUB9q+hCuwQCOFdDrNI/uQ3v5n6uiHIT/4=";

  doCheck = false;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-KL0eTYnDIbdA+z97mSt3Lo+EUbVDsn66yWQDXHuYYgk=";
  };

  postPatch = ''
    patchShebangs cmd/internal/hook/testdata/*.sh
  '';

  vendorHash = "sha256-UdFPKwRd5nBJ8TS3EnDdPA6YGhHdAFznUyAcxgc5NUc=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-YC6rrsRjlKYllv60mWFMlTNp8OgPGDA4Wi9/ALknkRg=";
  };

  vendorHash = "sha256-S7aJVA1YvgUB9q+hCuwQCOFdDrNI/uQ3v5n6uiHIT/4=";

  doCheck = false;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  checkFlags =
    let
      skippedTests = [
        # Network access
        "TestDNSProvider_addAndCleanupRecords"
        "TestDNSProvider_Cleanup"
        "TestDNSProvider_CleanUp"
        "TestDNSProvider_CleanUp_delete"
        "TestDNSProvider_Cleanup_emptyRecordset"
        "TestDNSProvider_CleanUp_error"
        "TestDNSProvider_CleanUp_multi"
        "TestDNSProvider_Cleanup_private"
        "TestDNSProvider_CleanUp_running"
        "TestDNSProvider_CleanUp_update"
        "TestDNSProvider_concurrentAddAndCleanupRecords"
        "TestDNSProvider_FindZoneAndRecordName"
        "TestDNSProvider_Present"
        "TestDNSProvider_Present_add"
        "TestDNSProvider_Present_compatibility"
        "TestDNSProvider_Present_create"
        "TestDNSProvider_Present_emptyZone"
        "TestDNSProvider_Present_error"
        "TestDNSProvider_Present_existing_TXT"
        "TestDNSProvider_Present_multi"
        "TestDNSProvider_Present_private"
        "TestDNSProvider_Present_running"
        "TestDNSProvider_Present_update"
        "Test_findZone"
        "TestNewNonceSource_notHoldingLockWhileMakingHTTPRequests"
        "TestPresentNoExistingRR"
        "TestPresentSkipExistingRR"
        "TestPresentWithExistingRR"
        "TestRESTProvider_CleanUp"
        "TestRESTProvider_Present"
        "TestSOAPProvider_CleanUp"
        "TestSOAPProvider_Present"
        "TestTokenTransport_RoundTrip"

        # Requires interactive terminal input
        "TestDNSProvider_manual"
      ];
    in
    [
      "-v"
      "-cover"
      "./..."
      "-skip=^(${lib.concatStringsSep "|" (map (test: "${test}($|/)") skippedTests)})"
    ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    description = "Let's Encrypt client and ACME library written in Go";
    license = lib.licenses.mit;
    homepage = "https://go-acme.github.io/lego/";
    teams = [ lib.teams.acme ];
    mainProgram = "lego";
  };

  passthru.tests = {
    lego-http = nixosTests.acme.http01-builtin;
    lego-dns = nixosTests.acme.dns01;
  };
})
