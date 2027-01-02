{
  lib,
  fetchFromGitHub,
  buildGoModule,
  enableUnfree ? true,
}:

buildGoModule (finalAttrs: {
  pname = "drone.io${lib.optionalString (!enableUnfree) "-oss"}";
  version = "2.28.4";

  src = fetchFromGitHub {
    owner = "harness";
    repo = "harness";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VZm1Xn5OSTLELscUW/+ClLYrW2ajHF9hFyBjDnkOXwY=";
  };

  vendorHash = "sha256-OscugHyC2SMtA4lZodmASheCpmwCToQh6GuNo0us9go=";

  tags = lib.optionals (!enableUnfree) [
    "oss"
    "nolimit"
  ];

  doCheck = false;

  meta = {
    description = "Continuous Integration platform built on container technology";
    mainProgram = "drone-server";
    homepage = "https://github.com/harness/harness";
    maintainers = with lib.maintainers; [
      vdemeester
      techknowlogick
    ];
    license = with lib.licenses; if enableUnfree then unfreeRedistributable else asl20;
  };
})
