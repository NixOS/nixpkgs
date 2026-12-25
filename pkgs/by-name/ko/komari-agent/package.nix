{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "komari-agent";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "komari-monitor";
    repo = "komari-agent";
    tag = finalAttrs.version;
    hash = "sha256-EyxQiX0Arv5MrFtP6/UeKtzL1oXopCIHD5JsYQZ8WqI=";
  };

  vendorHash = "sha256-bTSr1USO0GAqngBl2C4fSGO+ysNk3R/2xmVSN831gtU=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/komari-monitor/komari-agent/update.CurrentVersion=${finalAttrs.version}"
  ];

  # tests require network access
  doCheck = false;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--use-github-releases" ];
  };

  meta = {
    homepage = "https://github.com/komari-monitor/komari-agent";
    description = "Lightweight server probe for simple, efficient monitoring";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mlyxshi
    ];
    mainProgram = "komari-agent";
  };
})
