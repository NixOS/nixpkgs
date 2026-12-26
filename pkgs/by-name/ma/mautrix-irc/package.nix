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
  pname = "mautrix-irc";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "irc";
    rev = "f125731c89a3090268c7f4b14709843bfac75d12";
    hash = "sha256-O//5Txw9fxJSMFAneqcCsdGNltpx6crqc/aG7n+ncF0=";
  };

  vendorHash = "sha256-hzemx6QXGKEUANonWMrUxK8IyZmAFXQDnEFwhN6XLj8=";

  inherit withGoolm;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Matrix-IRC DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
  };
}
