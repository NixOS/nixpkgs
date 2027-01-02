{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jump-rs";
  version = "0.1.7";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "WowYouCanReallyDance";
    repo = "jump-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bXl/sb8W1xXxdOtwrUJKtqvHVGuVldlQIopDsD0Jb4Y=";
  };

  cargoHash = "sha256-+/8WTaoO7IsrO5MCObZ7sZCpR3E3dzFJd22cyRK5wpY=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Jump to a directory using a mnemonic tag";
    homepage = "https://github.com/WowYouCanReallyDance/jump-rs";
    changelog = "https://github.com/WowYouCanReallyDance/jump-rs/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "jump-rs";
    maintainers = with lib.maintainers; [ WowYouCanReallyDance ];
    platforms = lib.platforms.unix;
  };
})
