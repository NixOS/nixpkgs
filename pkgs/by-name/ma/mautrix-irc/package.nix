{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-irc";
  version = "0-unstable-2026-12-16";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "irc";
    rev = "f125731c89a3090268c7f4b14709843bfac75d12";
    hash = "sha256-O//5Txw9fxJSMFAneqcCsdGNltpx6crqc/aG7n+ncF0=";
  };

  vendorHash = "sha256-hzemx6QXGKEUANonWMrUxK8IyZmAFXQDnEFwhN6XLj8=";

  doCheck = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/mautrix/irc";
    description = "Matrix-IRC DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-irc";
  };
})
