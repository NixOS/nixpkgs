{
  lib,
  buildGo127Module,
  fetchFromGitHub,
}:

buildGo127Module (finalAttrs: {
  pname = "octo-sts";
  version = "0.15.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "octo-sts";
    repo = "app";
    tag = "v${finalAttrs.version}";
    hash = "sha256-osBa+v2Zihug5PhA1X2ZegK4FkS5nuUGrLQ8+cTRtug=";
  };

  vendorHash = "sha256-jTrApMT8Na/15x4KeRzpjCvlkgYRFJc5u+zA/vE80Hk=";

  # Upstream publishes container images for these two components.
  subPackages = [
    "cmd/app"
    "cmd/webhook"
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  preCheck = ''
    # unset to run all tests
    unset subPackages
  '';

  # Requires network access to fetch OIDC discovery documents
  checkFlags = [ "-skip=^TestCompile$" ];

  __darwinAllowLocalNetworking = true;

  postInstall = ''
    mv $out/bin/app $out/bin/octo-sts
    mv $out/bin/webhook $out/bin/octo-sts-webhook
  '';

  meta = {
    description = "GitHub App that acts like a Security Token Service (STS) for the GitHub API";
    homepage = "https://github.com/octo-sts/app";
    changelog = "https://github.com/octo-sts/app/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ytausch ];
    mainProgram = "octo-sts";
  };
})
