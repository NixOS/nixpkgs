{
  lib,
  buildGoModule,
  buildPackages,
  winboat,
}:

let
  go = buildPackages.go.overrideAttrs (previousAttrs: {
    env = previousAttrs.env // {
      CGO_ENABLED = 0;
    };
  });
in
buildGoModule.override { inherit go; } {
  inherit (winboat) version src;
  modRoot = "guest_server";
  pname = "winboat-guest-server";
  vendorHash = "sha256-vpBvSaqbbJ8sHNMm299z/3Qb7FKMWbr62amtKT3acYk=";

  env = {
    GOOS = "windows";
    GOARCH = "amd64";
    PACKAGE = "winboat-server";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${winboat.version}"
    "-X main.CommitHash=${winboat.src.rev}"
  ];

  __structuredAttrs = true;

  meta = {
    mainProgram = "winboat-server.exe";
    description = "Guest server for winboat";
    homepage = "https://github.com/TibixDev/winboat";
    changelog = "https://github.com/TibixDev/winboat/releases/tag/v${winboat.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      rexies
      ppom
    ];
    platforms = [ "x86_64-windows" ];
  };
}
