{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hans";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "friedrich";
    repo = "hans";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r1yL0rTHxdlhP0EF2gL0W6j5E0ESjafQfC9CZg4HVOo=";
  };

  cargoHash = "sha256-HnUK6Fz4W7EjHzNpInhgV1SPosJMpNjF7XBWHPw6/Xk=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = {
      inherit (nixosTests) hans;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "IP over ICMP tunnel";
    longDescription = ''
      Hans is a ping tunnel that carries IPv4 traffic over ICMP echo packets.
      This can be useful when Internet access is restricted by a firewall but
      pings are allowed.
    '';
    homepage = "https://code.gerade.org/hans/";
    changelog = "https://github.com/friedrich/hans/blob/v${finalAttrs.version}/CHANGES";
    license = lib.licenses.mit;
    platforms =
      lib.platforms.linux ++ lib.platforms.darwin ++ lib.platforms.freebsd ++ lib.platforms.openbsd;
    mainProgram = "hans";
    maintainers = with lib.maintainers; [
      friedrich
      paumr
    ];
  };
})
