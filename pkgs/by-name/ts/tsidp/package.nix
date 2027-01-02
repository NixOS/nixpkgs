{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
}:
buildGo127Module (finalAttrs: {
  pname = "tsidp";
  version = "0.0.21";

  src = fetchFromGitHub {
    owner = "tailscale";
    repo = "tsidp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1tWxqV+V4jbdhVVMQ+oxmIArs6puEK9UNAdLlT38pE0=";
  };

  vendorHash = "sha256-jbAFoiM/bhVkuxzCeUzgVCPt1Z3vNVEqtpW02Z5TaSo=";

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/tailscale/tsidp";
    changelog = "https://github.com/tailscale/tsidp/releases/tag/v${finalAttrs.version}";
    description = "Simple OIDC / OAuth Identity Provider (IdP) server for your tailnet";
    license = lib.licenses.bsd3;
    mainProgram = "tsidp";
    maintainers = with lib.maintainers; [ akotro ];
  };
})
