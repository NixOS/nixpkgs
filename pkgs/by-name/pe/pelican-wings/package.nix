{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "pelican-wings";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "pelican";
    repo = "wings";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jKaeOOVPFRfEAczSiHp/Klqk3rBWp6joxT84n5i36xc=";
  };

  vendorHash = "sha256-DqXKoi8uw5dbpK7tsu2qWq/kFG09SMX0HYhlE5JZng8=";

  env.CGO_ENABLED = "0";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/pelican/wings/system.Version=${finalAttrs.version}"
  ];

  __structuredAttrs = true;
  strictDeps = true;

  passthru = {
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "wings version";
        version = "v${finalAttrs.version}";
      };
      help = runCommand "wings-help-test" { } ''
        ${lib.getExe finalAttrs.finalPackage} --help
        touch $out
      '';
    };
  };

  # Skip checks that try to set setuid, setgid, sticky, which are blocked by the nix sandbox.
  checkFlags = [
    "-skip=^TestFilesystem_ChmodAppliesSpecialBitsFromUnixMode$|^TestFilesystem_ChmodKeepsSetgidAndSticky$"
  ];

  meta = {
    mainProgram = "wings";
    maintainers = with lib.maintainers; [
      oskardotglobal
      Svenum
      nullcube
      keenanweaver
    ];
    homepage = "https://pelican.dev";
    changelog = "https://github.com/pelican/wings/releases/tag/v${finalAttrs.version}";
    description = "Pelican's server control plane";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
