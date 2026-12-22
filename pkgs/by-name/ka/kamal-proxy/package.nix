{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "kamal-proxy";
  version = "0.10.4";

  src = fetchFromGitHub {
    owner = "basecamp";
    repo = "kamal-proxy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DCRtFCqDTBP5TGuFDkXAw5GTZcHg50bZDo+VtkMUTEc=";
  };

  vendorHash = "sha256-rsbYqhG6fbdYVtPZ8/xOwod1hUAZyL9gplFwlcOF0fs=";

  subPackages = [ "cmd/kamal-proxy" ];

  env.CGO_ENABLED = 0;

  ldflags = [ "-s" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight proxy server for Kamal";
    homepage = "https://github.com/basecamp/kamal-proxy";
    changelog = "https://github.com/basecamp/kamal-proxy/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "kamal-proxy";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ jasanfarah ];
  };
})
