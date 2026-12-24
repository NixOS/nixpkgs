{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "prometheus-klipper-exporter";
  version = "0.17.0";

  src = fetchFromGitHub {
    owner = "scross01";
    repo = "prometheus-klipper-exporter";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ZSr/GhPnBFkEvS3094oDhAv1zt808N019ZcVGf6yO/g=";
  };

  vendorHash = "sha256-7cNuFiCyv8pJc44+luXgzsfMDdEXyI7nEhg41Cp3XvA=";

  doCheck = true;

  passthru = {
    tests = {
      inherit (nixosTests.prometheus-exporters) process;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Prometheus Exporter for Klipper";
    homepage = "https://github.com/scross01/prometheus-klipper-exporter";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ wulfsta ];
    platforms = lib.platforms.linux;
  };
})
