{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  relic,
}:

buildGoModule (finalAttrs: {
  pname = "relic";
  version = "8.3.1";

  src = fetchFromGitHub {
    owner = "sassoftware";
    repo = "relic";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ps/lmqRjpjJtbox4C8sa/ke7vCQ9T49U2ZBpB9VsyU8=";
  };

  vendorHash = "sha256-nhHBhdxZ47yJ1bGgXw9LLaWWSMpwaNT0LC56cdnqRvY=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
    "-X=main.commit=${finalAttrs.src.rev}"
  ];

  passthru.tests = {
    version = testers.testVersion {
      package = relic;
    };
  };

  # Some of the tests use localhost networking. See discussion:
  # https://github.com/NixOS/nixpkgs/pull/374824
  __darwinAllowLocalNetworking = true;

  meta = {
    homepage = "https://github.com/sassoftware/relic";
    description = "Service and a tool for adding digital signatures to operating system packages for Linux and Windows";
    mainProgram = "relic";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ strager ];
  };
})
