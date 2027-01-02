{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "prometheus-dnssec-exporter";
  version = "0.2.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "chrj";
    repo = "prometheus-dnssec-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gAZYhkIQFUrYQ4O0TYaoaoOAX1nlAvBazFrzX4fJKZI=";
  };

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-i5q8S29gkIdrf5EqGkZEYYEvG27hKAu2ydGbtwxUH7o=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests.prometheus-exporters) dnssec; };
  };

  meta = {
    description = "DNSSEC Exporter for Prometheus";
    homepage = "https://github.com/chrj/prometheus-dnssec-exporter";
    changelog = "https://github.com/chrj/prometheus-dnssec-exporter/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      swendel
      weriomat
    ];
    mainProgram = "prometheus-dnssec-exporter";
  };
})
