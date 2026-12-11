{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pigeons";
  version = "0.2.5";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "n0-computer";
    repo = "pigeons";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+BMW80hcf3a2PYHyP3OZ9TynMkd5688xS1b6wPZQS5Q=";
  };

  cargoHash = "sha256-nfyKaeR4qdksNjs6lkP+5oA+pswzFwONrXCMkzUYIK8=";

  preCheck = ''
    export HOME="$NIX_BUILD_TOP"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Looks up the home directory in the user database but compares it with $HOME
    appendToVar checkFlags --skip=config::tests::config_path_for_user_lands_in_that_users_home
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Connect to any machine behind a NAT or firewall with plain SSH";
    homepage = "https://pigeons.computer";
    license = lib.licenses.OR [
      lib.licenses.asl20
      lib.licenses.mit
    ];
    maintainers = with lib.maintainers; [ hougo ];
    mainProgram = "pigeons";
  };
})
