{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "parca-debuginfo";
  version = "0.13.2";

  src = fetchFromGitHub {
    owner = "parca-dev";
    repo = "parca-debuginfo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-E27AIGj8AB2Q7HFpESphnDRxnQ37emKJlEiRpkQOQqU=";
  };

  vendorHash = "sha256-QLm88g9/TnU9gNVAacKkPDKgsVaZ4iwifLQmR6z5vtI=";

  ldflags = [
    "-X=main.version=${finalAttrs.version}"
    "-X=main.commit=${finalAttrs.src.rev}"
  ];

  meta = {
    description = "Command line utility for handling debuginfos";
    changelog = "https://github.com/parca-dev/parca-debuginfo/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/parca-dev/parca-debuginfo";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      brancz
      metalmatze
    ];
    platforms = lib.platforms.unix;
    mainProgram = "parca-debuginfo";
  };
})
