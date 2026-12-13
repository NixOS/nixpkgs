{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nixosTests,
}:

buildGoModule rec {
  pname = "fastly-exporter";
  version = "10.5.0";

  src = fetchFromGitHub {
    owner = "fastly";
    repo = "fastly-exporter";
    rev = "v${version}";
    hash = "sha256-ISBlNsyVUK46qL7gZ8w5uAq3HnggEEiVjIwBKmg5vWI=";
  };

  vendorHash = "sha256-2B/40aDmXc1SEDOCYjxd3dCKDe68gguNQYJhlEn2J+0=";

  passthru.tests = {
    inherit (nixosTests.prometheus-exporters) fastly;
  };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Prometheus exporter for the Fastly Real-time Analytics API";
    homepage = "https://github.com/fastly/fastly-exporter";
    license = lib.licenses.asl20;
    mainProgram = "fastly-exporter";
  };
}
