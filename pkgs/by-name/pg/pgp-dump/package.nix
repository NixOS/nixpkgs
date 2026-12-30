{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pgp-dump";
  version = "0.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rpgp";
    repo = "cli";
    tag = "pgp-dump-v${finalAttrs.version}";
    hash = "sha256-rGIHquQyhc2lSCS8Gor32J5IS4Znr93svjeeM3ToK+0=";
  };

  cargoHash = "sha256-VsS+mDGD66kxwDxKEy6oXIty11vE6KyPGsQrOhaUMhs=";

  cargoBuildFlags = [
    "--package"
    "pgp-dump"
  ];

  cargoTestFlags = [
    "--package"
    "pgp-dump"
    "--package"
    "pgp-json"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=pgp-dump-v(.*)" ];
  };

  meta = {
    description = "Inspect OpenPGP data, packet by packet and byte by byte";
    longDescription = ''
      pgp-dump is a CLI tool built on rPGP that inspects OpenPGP keys,
      signatures, and encrypted messages packet by packet and byte by byte,
      with support for OpenPGP v6 and post-quantum cryptography.
    '';
    homepage = "https://github.com/rpgp/cli";
    changelog = "https://github.com/rpgp/cli/releases/tag/pgp-dump-v${finalAttrs.version}";
    license = lib.licenses.OR [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "pgp-dump";
  };
})
