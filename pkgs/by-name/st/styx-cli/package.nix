{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "styx-cli";
  version = "5.0.0-rc.0";

  src = fetchFromGitHub {
    owner = "bearcove";
    repo = "styx";
    tag = "styx-cli-v${finalAttrs.version}";
    hash = "sha256-ogxqiKXdVuWZuMrVObGOLfV0t7snhRXtQhiGggvyvWY=";
  };

  postPatch = ''
    patchShebangs ./scripts
  '';

  cargoHash = "sha256-G9uymThlNbKI+QZa0/sXMUK0a7dK3I2iEYbojiZYdp4=";

  cargoBuildFlags = [
    "--package"
    "styx-cli"
  ];

  useNextest = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "styx-cli-v(.*)"
    ];
  };

  meta = {
    changelog = "https://github.com/bearcove/styx/releases/tag/styx-cli-v${finalAttrs.version}";
    description = "Document language for mortals";
    downloadPage = "https://github.com/bearcove/styx";
    homepage = "https://styx.bearcove.eu/";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = [ lib.maintainers.pyrox0 ];
    mainProgram = "styx";
  };
})
