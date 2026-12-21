{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "jsonnet-bundler";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "jsonnet-bundler";
    repo = "jsonnet-bundler";
    rev = "v${finalAttrs.version}";
    hash = "sha256-l6xPZOlTzAlCpllaBlM3GF60ivwOz3o/JCOuxpDKATg=";
  };

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  meta = {
    description = "Jsonnet package manager";
    homepage = "https://github.com/jsonnet-bundler/jsonnet-bundler";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ preisschild ];
    mainProgram = "jb";
  };
})
