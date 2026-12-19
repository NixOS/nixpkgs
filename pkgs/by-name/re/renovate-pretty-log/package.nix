{
  lib,
  buildGoModule,
  fetchFromGitLab,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "renovate-pretty-log";
  version = "0.8.2";
  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "tanna.dev";
    repo = "renovate-pretty-log";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hfGmIGbqbMRLZ/UsVyJCcdGsBs0bc56hAdOzer2TgoM=";
  };

  vendorHash = "sha256-BZPZy8mL5XKn0+PenHcsPQ0j6c2NanS1JpV+zeXXcck=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
    "-X=main.commit=${finalAttrs.src.rev}"
    "-X=main.date=1970-01-01T00:00:00Z"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utilities for exploring [Renovate](https://docs.renovatebot.com/) debug log files";
    homepage = "https://gitlab.com/tanna.dev/renovate-pretty-log";
    changelog = "https://gitlab.com/tanna.dev/renovate-pretty-log/-/releases/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "renovate-pretty-log";
  };
})
