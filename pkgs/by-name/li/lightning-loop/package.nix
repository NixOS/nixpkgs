{
  buildGo127Module,
  fetchFromGitHub,
  installShellFiles,
  lib,
}:

buildGo127Module (finalAttrs: {
  pname = "lightning-loop";
  version = "0.36.1-beta";

  src = fetchFromGitHub {
    owner = "lightninglabs";
    repo = "loop";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3IuwgpHgq9uHca+/Zc97tELMKoBNGqxHXPAhqSdy+5k=";
  };

  vendorHash = "sha256-sS2DbSIRytwfJG8jfmYsWiySSPdlbUSkKT3AOdOVYp4=";

  subPackages = [
    "cmd/loop"
    "cmd/loopd"
  ];

  env.CGO_ENABLED = 0;

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
  ];

  postInstall = ''
    installManPage docs/loop.1
  '';

  meta = {
    description = "Lightning Loop Client";
    homepage = "https://github.com/lightninglabs/loop";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      proofofkeags
      starius
    ];
  };
})
