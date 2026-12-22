{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "go-minimock";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "gojuno";
    repo = "minimock";
    rev = "v${finalAttrs.version}";
    hash = "sha256-jNdnAMbzOeMIj0phoAiManWes19p110KeUroMaUzih0=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-ychdyAxsfm3duPCZKEL/eTLHIsozQ1gOzKHJPh/Fvxg=";

  doCheck = true;

  subPackages = [
    "cmd/minimock"
    "."
  ];

  meta = {
    homepage = "https://github.com/gojuno/minimock";
    description = "Golang mock generator from interfaces";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ svrana ];
    mainProgram = "minimock";
  };
})
