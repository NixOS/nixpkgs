{
  lib,
  fetchFromGitHub,
  buildGoModule,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "webdav";
  version = "6.0.0";

  src = fetchFromGitHub {
    owner = "hacdias";
    repo = "webdav";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uB2pTOTNKA1T+wmZCOtVOl+rSlTeeE+FK/rM2r1/BXQ=";
  };

  vendorHash = "sha256-CBNyrCmE1gGzG+z9HvkLl9vbpQm85IO6hbA1BjHIKxg=";

  __darwinAllowLocalNetworking = true;

  passthru.tests.nixos = nixosTests.webdav;

  meta = {
    description = "Simple WebDAV server";
    homepage = "https://github.com/hacdias/webdav";
    changelog = "https://github.com/hacdias/webdav/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      pmy
      pbsds
    ];
    mainProgram = "webdav";
  };
})
