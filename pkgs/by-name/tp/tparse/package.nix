{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "tparse";
  version = "0.20.1";

  src = fetchFromGitHub {
    owner = "mfridman";
    repo = "tparse";
    rev = "v${finalAttrs.version}";
    hash = "sha256-NTu9DWWm1FEM/cE14pAIyOxsV8Ah3ilstbZs98otEVw=";
  };

  vendorHash = "sha256-FjmBjtgbOYYuMTgVzuHoiCmRxBkF9bIsQqNpVlRZaFo=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  meta = {
    description = "CLI tool for summarizing go test output. Pipe friendly. CI/CD friendly";
    mainProgram = "tparse";
    homepage = "https://github.com/mfridman/tparse";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ obreitwi ];
  };
})
