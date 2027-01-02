{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "go-tpc";
  version = "1.0.13";

  src = fetchFromGitHub {
    owner = "pingcap";
    repo = "go-tpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ImakrFnknET2KWSRll5hqIHP2T4KM5XbFXDbdONro1I=";
  };

  vendorHash = "sha256-Uh8mEALz9VEkp5dRCJuhw2y02Plo4w9tTb3kgKc5OhY=";

  ldflags = [
    "-s"
    "-w"
    "-X 'main.version=${finalAttrs.version}'"
  ];

  meta = {
    description = "Toolbox to benchmark TPC workloads in Go";
    homepage = "https://github.com/pingcap/go-tpc";
    license = lib.licenses.asl20;
    mainProgram = "go-tpc";
    maintainers = with lib.maintainers; [ lks ];
  };
})
