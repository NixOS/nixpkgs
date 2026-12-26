{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "gocover-cobertura";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "boumenot";
    repo = "gocover-cobertura";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-3k0kRTRqAqDnQ0YM48dHv3fFGH0pFLY+NtK5HGPIjtM=";
  };

  deleteVendor = true;
  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Simple helper tool for generating XML output in Cobertura format for CIs like Jenkins and others from go tool cover output";
    homepage = "https://github.com/boumenot/gocover-cobertura";
    license = lib.licenses.mit;
    mainProgram = "gocover-cobertura";
    maintainers = with lib.maintainers; [
      gabyx
      hmajid2301
    ];
  };
})
