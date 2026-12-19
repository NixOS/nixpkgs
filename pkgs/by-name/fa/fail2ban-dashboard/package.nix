{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nixosTests,
}:

buildGo127Module rec {
  pname = "fail2ban-dashboard";
  version = "0.14.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "webishdev";
    repo = "fail2ban-dashboard";
    tag = "v${version}";
    hash = "sha256-DOwSagXzNAfB1ePztvtmR26jBVOvmHgXdqAwHj50wCo=";
  };

  vendorHash = "sha256-aCQ8KhoQ27pjjce5CpYNX4817EXDyDLCB+/1M0plQnc=";

  ldflags = [
    "-s"
    "-X main.Version=${version}"
  ];

  passthru.tests.nixos = nixosTests.fail2ban-dashboard;

  meta = {
    description = "Web based dashboard for fail2ban";
    homepage = "https://github.com/webishdev/fail2ban-dashboard";
    changelog = "https://github.com/webishdev/fail2ban-dashboard/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ matthiasbeyer ];
    platforms = lib.platforms.linux;
    mainProgram = "fail2ban-dashboard";
  };
}
