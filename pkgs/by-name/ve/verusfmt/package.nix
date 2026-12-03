{
  lib,
  fetchFromGitHub,
  rustPlatform,
  rustfmt,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "verusfmt";
  version = "0.7.4";

  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verusfmt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Zaw90tm6R8hhcwLGyotNmoW86ZHQPmn/iqJvHqxXCbM=";
  };

  cargoHash = "sha256-uZwL5DTdcvpNkuTDh3YJY9/SPWm5yDRi/5qBldhd6ro=";

  # Disable the self-updater ('axoupdater' feature)
  buildNoDefaultFeatures = true;

  nativeCheckInputs = [
    rustfmt
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Opinionated formatter for Verus";
    homepage = "https://github.com/verus-lang/verusfmt";
    license = lib.licenses.mit;
    mainProgram = "verusfmt";
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
