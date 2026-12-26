{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "metallb-controller";
  version = "0.16.2";

  src = fetchFromGitHub {
    owner = "metallb";
    repo = "metallb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qpBKtz6i4hrEwWcDeUyui7DT/nlHoBOxxTrM3BDOIFU=";
  };

  vendorHash = "sha256-1ogy7I3B+uzmJF17AY1hfLNzrRJNKnPnFQw2o3LZG9c=";

  subPackages = [ "controller" ];

  env.CGO_ENABLED = 0;

  ldflags = [ "-s" ];

  __structuredAttrs = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Kubernetes controller that assigns IP addresses to `LoadBalancer` services";
    homepage = "https://metallb.io";
    changelog = "https://metallb.io/release-notes/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kiara ];
    mainProgram = "controller";
    platforms = lib.platforms.linux;
  };
})
