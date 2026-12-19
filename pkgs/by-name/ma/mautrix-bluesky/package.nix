{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-bluesky";
  # mautrix-bsky hasn't seen releases since 2025, but there are important changes like
  # bumps to mautrix-go
  version = "25.10-unstable-2026-12-05";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "bluesky";
    rev = "36d9fa307712fc3c4ac71249085abf8991d4b9c4";
    hash = "sha256-P1zwlVzul6PWr9zmzlg7G/ls3d8Hhh+eMyVCaNk6F1s=";
  };

  vendorHash = "sha256-dkcOc5Gwayeiq9n8N4TZ1VvzJ80BwysFGQdw7zacqjE=";

  ldflags = [
    "-X"
    "main.Tag=v0.2510.0"
  ];

  doCheck = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/mautrix/bluesky";
    description = "Matrix-Bluesky DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-bluesky";
  };
})
