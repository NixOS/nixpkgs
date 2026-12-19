{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  rustfmt,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "verusfmt";
  version = "0.7.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verusfmt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Zaw90tm6R8hhcwLGyotNmoW86ZHQPmn/iqJvHqxXCbM=";
  };

  cargoHash = "sha256-uZwL5DTdcvpNkuTDh3YJY9/SPWm5yDRi/5qBldhd6ro=";

  # drop axoupdater self-updater
  buildNoDefaultFeatures = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  nativeCheckInputs = [ rustfmt ];

  postInstall = ''
    wrapProgram $out/bin/verusfmt --suffix PATH : ${lib.makeBinPath [ rustfmt ]}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Opinionated formatter for Verus";
    homepage = "https://github.com/verus-lang/verusfmt";
    changelog = "https://github.com/verus-lang/verusfmt/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ anish ];
    mainProgram = "verusfmt";
  };
})
