{
  lib,
  buildGoModule,
  fetchFromGitHub,
  curlie,
  testers,
}:

buildGoModule (finalAttrs: {
  pname = "curlie";
  version = "1.9.0";

  src = fetchFromGitHub {
    owner = "rs";
    repo = "curlie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-758tkHgnmqlFJYOQFlUC4pdjuKnTsDsNQdsj4sD1VTk=";
  };

  vendorHash = "sha256-GBccl8V87u26dtrGpHR+rKqRBqX6lq1SBwfsPvj/+44=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  passthru.tests.version = testers.testVersion {
    package = curlie;
    command = "curlie version";
  };

  meta = {
    description = "Frontend to curl that adds the ease of use of httpie, without compromising on features and performance";
    homepage = "https://rs.github.io/curlie/";
    maintainers = with lib.maintainers; [ ma27 ];
    license = lib.licenses.mit;
    mainProgram = "curlie";
  };
})
