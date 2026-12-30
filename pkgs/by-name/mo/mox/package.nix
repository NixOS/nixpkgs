{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "mox";
  version = "0.0.18";

  src = fetchFromGitHub {
    owner = "mjl-";
    repo = "mox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cRQ0Rvn8OrhiRRfJhDjwFUR0Z6SClu+rDxu1HBue/SM=";
  };

  # set the version during buildtime
  patches = [ ./version.patch ];

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/mjl-/mox/moxvar.Version=${finalAttrs.version}"
    "-X github.com/mjl-/mox/moxvar.VersionBare=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Modern full-featured open source secure mail server for low-maintenance self-hosted email";
    mainProgram = "mox";
    homepage = "https://github.com/mjl-/mox";
    changelog = "https://updates.xmox.nl/changelog";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      kotatsuyaki
    ];
    teams = with lib.teams; [ ngi ];
  };
})
