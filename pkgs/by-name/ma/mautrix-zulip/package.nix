{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-zulip";
  # mautrix-zulip hasn't seen releases since 2025, but there are important changes like
  # bumps to mautrix-go
  version = "0.2511.0-unstable-2026-11-25";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "zulip";
    rev = "6ead0e6332e7734b9343f3fa493a2f3151916bb4";
    hash = "sha256-pgm+TPUvJFV4kSAXzWb3stTyw0hwrzhJNbyvKJ0bVUk=";
  };

  vendorHash = "sha256-EFKKYdw6lz1wl1mzkYhCzIssN6gZZeErjSxIb2LArFU=";

  ldflags = [
    "-X"
    "main.Tag=v0.2511.0"
  ];

  # will become the default at the next release, other bridges already use it
  tags = [ "goolm" ];

  doCheck = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/mautrix/zulip";
    description = "Matrix-Zulip DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-zulip";
  };
})
