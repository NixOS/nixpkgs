{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
  mautrix-gmessages,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-gmessages";
  version = "0.2612.0";
  tag = "v0.2612.0";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "gmessages";
    inherit (finalAttrs) tag;
    hash = "sha256-MZkPllaHRn/mg7jhYAYAOs450SyzVA8ZtGGTAZCZhm8=";
  };

  vendorHash = "sha256-AhaFI0sYuShUsZx+PhDiemUiAo1ZCexZMABUiA9Kuk0=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  doCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = mautrix-gmessages;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Matrix-Google Messages puppeting bridge";
    homepage = "https://github.com/mautrix/gmessages";
    changelog = "https://github.com/mautrix/gmessages/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      sumnerevans
      logn
    ];
    mainProgram = "mautrix-gmessages";
  };
})
