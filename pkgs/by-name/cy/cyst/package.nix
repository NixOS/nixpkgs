{
  fetchFromGitHub,
  lib,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cyst";
  version = "0.2.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "SquirrelJetpack";
    repo = "cyst";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ojXN7wa81DPihfigHmLq9a6WVozPBh8kM2SErGWFmU4=";
  };

  cargoHash = "sha256-BwDfIYx+eZ6sPMZfeT7dIYkXlzNyLwkhSytbZ6YQ5Is=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/Squirreljetpack/cyst";
    description = "systemd TUI and CLI";
    license = lib.licenses.agpl3Only;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [ poz ];
    mainProgram = "cyst";
  };
})
