{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "jsonnet-language-server";
  version = "0.18.0";

  src = fetchFromGitHub {
    owner = "grafana";
    repo = "jsonnet-language-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GEHVYxyw2hwDAI70RGm89h+RuWtS4YZmNbuRR50L4q0=";
  };

  vendorHash = "sha256-w/9p7Mpu/dKdACSr/APpn9qfCWCvvyASwprD7DC8PEM=";

  ldflags = [
    "-s"
    "-w"
    "-X 'main.version=${finalAttrs.version}'"
  ];

  meta = {
    description = "Language Server Protocol server for Jsonnet";
    mainProgram = "jsonnet-language-server";
    homepage = "https://github.com/grafana/jsonnet-language-server";
    changelog = "https://github.com/grafana/jsonnet-language-server/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ hardselius ];
  };
})
