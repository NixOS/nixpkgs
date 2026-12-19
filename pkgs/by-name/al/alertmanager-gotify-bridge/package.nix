{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "alertmanager-gotify-bridge";
  version = "2.3.4";

  src = fetchFromGitHub {
    owner = "DRuggeri";
    repo = "alertmanager_gotify_bridge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kdiSRWK3cFBSlm+gRJ/4SMJzxjbkbyK+D8JPUe7fBJA=";
  };

  vendorHash = "sha256-2939m89RotruceaKbuF1X5/YeAnKUz8FUKHEZWEoTSg=";

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/alertmanager_gotify_bridge";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Bridge between Prometheus AlertManager and a Gotify server";
    homepage = "https://github.com/DRuggeri/alertmanager_gotify_bridge";
    changelog = "https://github.com/DRuggeri/alertmanager_gotify_bridge/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ juli0604 ];
    mainProgram = "alertmanager_gotify_bridge";
  };
})
