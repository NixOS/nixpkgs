{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  nix-update-script,
  acr-cli,
}:
buildGoModule (finalAttrs: {
  pname = "acr-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.21";
=======
<<<<<<< HEAD
  version = "0.21";
=======
  version = "0.22";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.22";
=======
  version = "0.21";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Azure";
    repo = "acr-cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-lJd1Q0LzJDqmfnf78xLTvLrO797hm35A8WmSE+TH62U=";
=======
<<<<<<< HEAD
    hash = "sha256-lJd1Q0LzJDqmfnf78xLTvLrO797hm35A8WmSE+TH62U=";
=======
    hash = "sha256-byiG1HwSqgX0lKg929eNVQ5BBDpbN20MGBC0Qjpotic=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-byiG1HwSqgX0lKg929eNVQ5BBDpbN20MGBC0Qjpotic=";
=======
    hash = "sha256-lJd1Q0LzJDqmfnf78xLTvLrO797hm35A8WmSE+TH62U=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/Azure/acr-cli/version.Version=${finalAttrs.version}"
    "-X=github.com/Azure/acr-cli/version.Revision=${finalAttrs.src.rev}"
  ];

  executable = [ "acr" ];

  # Required for some tests on darwin.
  __darwinAllowLocalNetworking = true;

  # Test checks for legacy error which has been changed in newer go versions.
  checkFlags = [ "-skip=^TestParseDuration|^TestPurgeDanglingManifestsWithAgoAndKeep" ];

  passthru.tests.version = testers.testVersion {
    package = acr-cli;
    command = "acr version";
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command Line Tool for interacting with Azure Container Registry Images";
    homepage = "https://github.com/Azure/acr-cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hausken ];
    mainProgram = "acr-cli";
  };
})
