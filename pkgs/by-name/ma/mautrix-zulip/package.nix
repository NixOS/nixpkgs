{
  lib,
  fetchFromGitHub,
  mkMautrixBridge,
  nix-update-script,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge {
  pname = "mautrix-zulip";
  # mautrix-zulip hasn't seen releases since 2025, but there are important changes like
  # bumps to mautrix-go
  version = "25.11-unstable-2026-11-25";
  # the latest release, reported by `--version`
  tag = "v0.2511.0";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "zulip";
    rev = "6ead0e6332e7734b9343f3fa493a2f3151916bb4";
    hash = "sha256-pgm+TPUvJFV4kSAXzWb3stTyw0hwrzhJNbyvKJ0bVUk=";
  };

  vendorHash = "sha256-EFKKYdw6lz1wl1mzkYhCzIssN6gZZeErjSxIb2LArFU=";

  inherit withGoolm;

  # --version only reports the release, not the unstable version
  doInstallCheck = false;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Matrix-Zulip DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
  };
}
