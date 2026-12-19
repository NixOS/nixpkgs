{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pigeons";
  version = "0.2.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "n0-computer";
    repo = "pigeons";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Groiitya3fQa9wyTlQZItAv3zoJzPxql91wtku5C0gA=";
  };

  cargoHash = "sha256-FvqWeb6j8yfvI7QYU9mY7wr07uCIHQI2LyIk/ElB24w=";

  preCheck = ''
    export HOME="$NIX_BUILD_TOP"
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
