{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "prometheus-opnsense-exporter";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.20";
=======
<<<<<<< HEAD
  version = "0.0.20";
=======
  version = "0.0.23";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.23";
=======
  version = "0.0.20";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "AthennaMind";
    repo = "opnsense-exporter";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3gvczi8hqXqFtWFuyOqzqeDE+U+3vT0E52d1oGrLDM8=";
=======
<<<<<<< HEAD
    hash = "sha256-3gvczi8hqXqFtWFuyOqzqeDE+U+3vT0E52d1oGrLDM8=";
=======
    hash = "sha256-BsLkBiZ1TBPyhLR4bAaX5aC2hnTUgsPpnAkvMqRPWGE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-BsLkBiZ1TBPyhLR4bAaX5aC2hnTUgsPpnAkvMqRPWGE=";
=======
    hash = "sha256-3gvczi8hqXqFtWFuyOqzqeDE+U+3vT0E52d1oGrLDM8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/prometheus/common/version.BuildDate=1970-01-01T00:00:00Z"
    "-X github.com/prometheus/common/version.BuildUser=nix@nixpkgs"
    "-X github.com/prometheus/common/version.Branch=master"
    "-X github.com/prometheus/common/version.Revision=${finalAttrs.src.rev}"
    "-X github.com/prometheus/common/version.Version=${finalAttrs.version}"
  ];
  vendorHash = null;
  passthru.updateScript = nix-update-script { };
  doInstallCheck = true;
  meta = {
    changelog = "https://github.com/AthennaMind/opnsense-exporter/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/AthennaMind/opnsense-exporter";
    description = "Prometheus exporter for opnsense firewall appliances";
    license = lib.licenses.asl20;
    mainProgram = "opnsense-exporter";
    maintainers = with lib.maintainers; [ paepcke ];
  };
})
