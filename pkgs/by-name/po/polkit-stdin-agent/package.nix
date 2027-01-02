{
  lib,
  rustPlatform,
  fetchFromCodeberg,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "polkit-stdin-agent";
  version = "0.3.5";

  src = fetchFromCodeberg {
    owner = "r-vdp";
    repo = "polkit-stdin-agent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZiLnY9JxfPBFKUj1ELaS0GWuv5dxdE5uJvZWNBrPRRw=";
  };

  cargoHash = "sha256-DwGxT+HxPvhCCt1efrIjVDIG3Ai52QcPQwiJ/4dkX2g=";

  __structuredAttrs = true;

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) nixos-rebuild-target-host; };
  };

  meta = {
    description = "Non-interactive polkit authentication agent that answers PAM prompts from a file descriptor";
    longDescription = ''
      Registers a per-process polkit authentication agent for a wrapped
      command and answers the PAM conversation from a file descriptor
      instead of /dev/tty, giving run0 / systemd-run the same
      "password on stdin" ergonomics as `sudo --stdin`.

      Used by `nixos-rebuild --elevate=run0 --ask-elevate-password` to
      authenticate on a target host over SSH without allocating a TTY.
    '';
    homepage = "https://codeberg.org/r-vdp/polkit-stdin-agent";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rvdp ];
    platforms = lib.platforms.linux;
    mainProgram = "polkit-stdin-agent";
  };
})
