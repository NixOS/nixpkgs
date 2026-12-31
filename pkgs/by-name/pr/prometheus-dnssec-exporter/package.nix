{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "prometheus-dnssec-exporter";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "chrj";
    repo = "prometheus-dnssec-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gAZYhkIQFUrYQ4O0TYaoaoOAX1nlAvBazFrzX4fJKZI=";
  };

  vendorHash = "sha256-i5q8S29gkIdrf5EqGkZEYYEvG27hKAu2ydGbtwxUH7o=";

  meta = {
    homepage = "https://github.com/chrj/prometheus-dnssec-exporter";
    description = "DNSSEC Exporter for Prometheus";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ swendel ];
  };
})
