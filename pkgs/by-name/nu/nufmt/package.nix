{
  lib,
  fetchFromGitHub,
  nix-update-script,
  rustPlatform,
  stdenv,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nufmt";
  version = "0.1.7";

  src = fetchFromGitHub {
    owner = "nushell";
    repo = "nufmt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X4PsolsQreov1xvM8BXwc6yUSz+l1LqZfeTu8KewEdg=";
  };

  cargoHash = "sha256-G2ZMiNcfPZhYeCYxiHGW4OIa7YjYKNBF46bPILkKQwE=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ rustPlatform.bindgenHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Nushell formatter";
    homepage = "https://github.com/nushell/nufmt";
    changelog = "https://github.com/nushell/nufmt/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      khaneliman
    ];
    mainProgram = "nufmt";
  };
})
