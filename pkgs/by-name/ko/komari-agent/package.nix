{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "komari-agent";
  version = "1.6.20";

  src = fetchFromGitHub {
    owner = "komari-monitor";
    repo = "komari-agent";
    tag = finalAttrs.version;
    hash = "sha256-MLTQZHB19o662xiYLoAEw5O11UaccwiFq5R4Hs1Tk7k=";
  };

  vendorHash = "sha256-Pj2uk9SrxfMrQ4NOztHFjBkrrQQa41WhX+XfNbEwzfQ=";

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
