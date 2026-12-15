{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  risor,
}:

buildGoModule (finalAttrs: {
  pname = "risor";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "deepnoodle-ai";
    repo = "risor";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KYqaDV0x0jvFOzMMxqzIRAli1tU+40Oyp1SNyPretEg=";
  };

  proxyVendor = true;
  vendorHash = "sha256-4V6MwqZu7gMiC6Ro+l3tH2xX6p+0kChBHf6dVm62NYQ=";

  subPackages = [
    "cmd/risor"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
  ];

  passthru.tests = {
    version = testers.testVersion {
      package = risor;
      command = "risor version";
    };
  };

  meta = {
    description = "Fast and flexible scripting for Go developers and DevOps";
    mainProgram = "risor";
    homepage = "https://github.com/deepnoodle-ai/risor";
    changelog = "https://github.com/deepnoodle-ai/risor/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
