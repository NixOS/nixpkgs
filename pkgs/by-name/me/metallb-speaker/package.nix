{
  buildGoModule,
  metallb-controller,
}:

buildGoModule {
  pname = "metallb-speaker";

  inherit (metallb-controller) version src vendorHash;

  subPackages = [ "speaker" ];

  env.CGO_ENABLED = 0;

  ldflags = [ "-s" ];

  __structuredAttrs = true;

  meta = {
    description = "Kubernetes node agent that announces the IP addresses of `LoadBalancer` services";
    mainProgram = "speaker";
    inherit (metallb-controller.meta)
      homepage
      changelog
      license
      maintainers
      platforms
      ;
  };
}
