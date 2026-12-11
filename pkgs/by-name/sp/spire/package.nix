{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nixosTests,
  openssl,
}:

buildGoModule (finalAttrs: {
  pname = "spire";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.16.0";
=======
<<<<<<< HEAD
  version = "1.16.0";
=======
  version = "1.16.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.16.1";
=======
  version = "1.16.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  outputs = [
    "out"
    "agent"
    "server"
    "oidc"
  ];

  src = fetchFromGitHub {
    owner = "spiffe";
    repo = "spire";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    sha256 = "sha256-tZZNekIoik4BXi+xAcsg+Sxuw0QSI1RpmdYWTmUvOlk=";
=======
<<<<<<< HEAD
    sha256 = "sha256-tZZNekIoik4BXi+xAcsg+Sxuw0QSI1RpmdYWTmUvOlk=";
=======
    sha256 = "sha256-PSeKswsfOSV64MNU/DLA7Emazm5DRcg88U/8E4K5M7Y=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    sha256 = "sha256-PSeKswsfOSV64MNU/DLA7Emazm5DRcg88U/8E4K5M7Y=";
=======
    sha256 = "sha256-tZZNekIoik4BXi+xAcsg+Sxuw0QSI1RpmdYWTmUvOlk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # Needed for github.co/google/go-tpm-tools/simulator  which contains non-go files that `go mod vendor` strips
  proxyVendor = true;
<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-h4NVzDZFypZbBM4WIh6bRTRe0gs0H6FDsGCdgDBlii8=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-h4NVzDZFypZbBM4WIh6bRTRe0gs0H6FDsGCdgDBlii8=";
=======
  vendorHash = "sha256-0zgePU3En/uKDG/RaiZEZeMML5T0nOb1+Cs/zOn30Ik=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-0zgePU3En/uKDG/RaiZEZeMML5T0nOb1+Cs/zOn30Ik=";
=======
  vendorHash = "sha256-h4NVzDZFypZbBM4WIh6bRTRe0gs0H6FDsGCdgDBlii8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  buildInputs = [ openssl ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/spiffe/spire/pkg/common/version.gittag=${finalAttrs.version}"
  ];

  subPackages = [
    "cmd/spire-agent"
    "cmd/spire-server"
    "support/oidc-discovery-provider"
  ];

  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      skippedTests = [
        # wants to reach remote TUF mirror
        "TestDockerConfig"
        "TestPlugin"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  preCheck = ''
    # unset to run all tests
    unset subPackages
  '';

  # Usually either the agent or server is needed for a given use case, but not both
  postInstall = ''
    mkdir -vp $agent/bin $server/bin $oidc/bin
    mv -v $out/bin/spire-agent $agent/bin/
    mv -v $out/bin/spire-server $server/bin/
    mv -v $out/bin/oidc-discovery-provider $oidc/bin/

    ln -vs $agent/bin/spire-agent $out/bin/spire-agent
    ln -vs $server/bin/spire-server $out/bin/spire-server
    ln -vs $oidc/bin/oidc-discovery-provider $out/bin/oidc-discovery-provider
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    for bin in $out/bin/*; do
      $bin -h
      if [ "$($bin --version 2>&1)" != "${finalAttrs.version}" ]; then
        echo "$bin version does not match"
        exit 1
      fi
    done

    runHook postInstallCheck
  '';

  passthru.tests = {
    inherit (nixosTests) spire;
  };

  meta = {
    description = "SPIFFE Runtime Environment";
    homepage = "https://spiffe.io/";
    downloadPage = "https://github.com/spiffe/spire";
    changelog = "https://github.com/spiffe/spire/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      fkautz
      jk
      mjm
      arianvp
    ];
  };
})
