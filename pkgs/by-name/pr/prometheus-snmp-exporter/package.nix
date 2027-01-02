{
  lib,
  buildGoModule,
  fetchFromGitHub,
  net-snmp,
  versionCheckHook,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "snmp_exporter";
  version = "0.31.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "prometheus";
    repo = "snmp_exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vpCBDfG5jzxuNUC6iwLiwnP72jLCVGAWFI9jVYbLNAM=";
  };

  vendorHash = "sha256-pt/m/I+cW/JDnfiShYExqcWIb+kBWpxF4c0jAnTVdkY=";

  buildInputs = [ net-snmp ];

  ldflags = [
    "-s"
    "-X github.com/prometheus/common/version.Branch=master"
    "-X github.com/prometheus/common/version.BuildDate=unknown"
    "-X github.com/prometheus/common/version.BuildUser=nix@nixpkgs"
    "-X github.com/prometheus/common/version.Revision=${finalAttrs.src.rev}"
    "-X github.com/prometheus/common/version.Version=${finalAttrs.version}"
    "-X github.com/prometheus/snmp_exporter/config.Version=${finalAttrs.version}"
  ];

  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.tests = { inherit (nixosTests.prometheus-exporters) snmp; };

  meta = {
    description = "SNMP Exporter for Prometheus";
    homepage = "https://github.com/prometheus/snmp_exporter";
    changelog = "https://github.com/prometheus/snmp_exporter/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ Frostman ];
    mainProgram = "snmp_exporter";
  };
})
