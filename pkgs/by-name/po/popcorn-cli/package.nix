{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  pkg-config,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "popcorn-cli";
  version = "1.3.34";

  src = fetchFromGitHub {
    owner = "gpu-mode";
    repo = "popcorn-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eA7PfklteTR+LgU1u8ApEhjPe6Ps7krvsN6frzGN5gI=";
  };

  cargoHash = "sha256-hVmsLNBZLXP6fqc30Q6ZAVYlLTIJKWujNStuEPFDeYk=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  env.CLI_VERSION = finalAttrs.version;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for submitting solutions to the Popcorn Discord Bot";
    homepage = "https://github.com/gpu-mode/popcorn-cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ethanthoma ];
    mainProgram = "popcorn-cli";
  };
})
