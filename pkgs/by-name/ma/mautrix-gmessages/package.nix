{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  mautrix-gmessages,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-gmessages";
  version = "26.12";
  tag =
    let
      parts = lib.splitString "." finalAttrs.version;
    in
    "v0.${builtins.elemAt parts 0}${builtins.elemAt parts 1}.${
      if builtins.length parts == 2 then "0" else builtins.elemAt parts 2
    }";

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
    updateScript = ./update.sh;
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
