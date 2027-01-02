{
  lib,
  buildGoModule,
  versionCheckHook,
  fetchFromGitHub,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "unpoller";
  version = "5.6.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "unpoller";
    repo = "unpoller";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2/cRA/W+5L2l7IcpjagbxBjx+yNulMk4QhQYV9Pv0mU=";
  };

  vendorHash = "sha256-9B6Lhi7jWn5u2Iig3c49ky8kYaNlFiefIVwYdnOEsIo=";

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
    "-X=main.commit=${finalAttrs.src.rev}"
    "-X=main.date=1970-01-01T00:00:00Z"
    "-X=main.builtBy=goreleaser"
    "-X=golift.io/version.Version=${finalAttrs.version}"
    "-X=golift.io/version.Branch=${finalAttrs.src.rev}"
    "-X=golift.io/version.BuildDate=1970-01-01T00:00:00Z"
    "-X=golift.io/version.BuildUser=goreleaser"
    "-X=golift.io/version.Revision=1"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.tests = { inherit (nixosTests.prometheus-exporters) unpoller; };

  meta = {
    description = "Collect ALL UniFi Controller, Site, Device & Client Data - Export to InfluxDB or Prometheus";
    homepage = "https://github.com/unpoller/unpoller";
    changelog = "https://github.com/unpoller/unpoller/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Frostman ];
    mainProgram = "unpoller";
  };
})
